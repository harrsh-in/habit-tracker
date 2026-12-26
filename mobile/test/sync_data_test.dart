import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/activities.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/default_categories.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_data.dart';
import 'package:nudge/core/sync/sync_rows.dart';
import 'package:nudge/features/categories/save_category.dart';

import 'fake_server.dart';
import 'habit_fixtures.dart';

void main() {
  late FakeServer server;
  late AppDatabase phone;
  late AppDatabase otherPhone;
  // Two phones, each with its own database.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    server = FakeServer();
    phone = AppDatabase(NativeDatabase.memory());
    otherPhone = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => (phone.close(), otherPhone.close()).wait);

  Future<void> sync(
    AppDatabase database, {
    Account? account,
    bool Function()? isCurrent,
  }) => syncData(
    database,
    SyncApi(server.client),
    account ?? testAccount,
    isCurrent: isCurrent ?? () => true,
  );
  final habit = habitItem(
    rule: const Recurrence(type: RepeatType.weekdays, days: {1, 5}).toRule(),
    time: '09:05',
    end: '2027-01-01',
    target: 5,
  );
  Future<void> addHabit(AppDatabase database) =>
      database.into(database.actions).insert(habit);
  Future<Entry> entryOn(AppDatabase database) =>
      database.select(database.entries).getSingle();
  Future<void> note(AppDatabase database, String text, DateTime time) =>
      withClock(
        Clock.fixed(time),
        () => saveEntry(database, 'h', testToday, note: Value(text)),
      );
  int requestsTo(String path) =>
      server.requests.where((request) => request.url.path == path).length;

  test('another phone gets every row as it was saved', () async {
    await addHabit(phone);
    await saveAmount(phone, 'h', testToday, amount: 6, target: 5);
    await sync(phone);
    await sync(otherPhone);

    final item = await otherPhone.select(otherPhone.actions).getSingle();
    expect(item.copyWith(syncedAt: const Value(null)), habit);
    final (saved, copy) = (await entryOn(phone), await entryOn(otherPhone));
    expect(copy, saved);
    final activity = await activitiesOf(otherPhone, 'h', testToday).getSingle();
    expect((activity.status, activity.amount), (ItemStatus.done, 6));
    expect(server.requests.last.headers['authorization'], testBearer);
  });

  test('what is sent once is not sent or read back again', () async {
    await addHabit(phone);
    await sync(phone);
    expect((await unsentRows(phone)).isEmpty, isTrue);
    await sync(phone);
    expect(requestsTo('/sync/push'), 1);
    expect(server.requests.last.url.query, 'after=1');
  });

  test('the last write wins on both phones', () async {
    await addHabit(phone);
    await sync(phone);
    await sync(otherPhone);
    await note(otherPhone, 'late', testToday.add(const Duration(hours: 2)));
    await note(phone, 'early', testToday.add(const Duration(hours: 1)));
    await sync(otherPhone);
    await sync(phone);
    await sync(otherPhone);

    expect((await entryOn(phone)).note, 'late');
    expect((await entryOn(otherPhone)).note, 'late');
  });

  test('a change wins although the clock was set back', () async {
    await addHabit(phone);
    await note(phone, 'first', testToday);
    await sync(phone);
    await note(phone, 'second', testToday.subtract(const Duration(days: 9)));
    await sync(phone);
    await sync(otherPhone);
    expect((await entryOn(otherPhone)).note, 'second');
  });

  test('a cleared value and a delete reach the other phone', () async {
    await addHabit(phone);
    await saveCategory(
      phone,
      name: 'Garden',
      icon: 'Shapes',
      color: categoryPalette.first,
    );
    await note(phone, 'good', testToday);
    await sync(phone);
    await sync(otherPhone);
    await resetEntry(phone, 'h', testToday);
    await deleteCategory(phone, 'health');
    await sync(phone);
    await sync(otherPhone);

    final reset = await entryOn(otherPhone);
    expect((reset.note, reset.deletedAt == null), (null, false));
    final item = await otherPhone.select(otherPhone.actions).getSingle();
    expect(item.categoryId, otherCategoryId);
  });

  test('a long history comes in pages, the newest days first', () async {
    await addHabit(phone);
    final days = [
      for (var day = 0; day < 300; day++) DateTime(2025, 1, 1 + day),
    ];
    for (final day in days) {
      await saveEntry(phone, 'h', day, status: ItemStatus.done);
    }
    await sync(phone);
    // 14 categories, 1 habit, 300 entries and 300 activities.
    expect(requestsTo('/sync/push'), 2);

    server.sync.rowsPerPage = 100;
    Future<List<String>> dates() async => [
      for (final entry in await otherPhone.select(otherPhone.entries).get())
        entry.date,
    ];
    // Cut off after the first page.
    var left = 1;
    await sync(otherPhone, isCurrent: () => left-- > 0);
    expect(await dates(), hasLength(51));
    expect(await dates(), contains(isoDate(days.last)));

    // A day that was read already, changed before the rest has come.
    await saveEntry(phone, 'h', days.last, note: const Value('late'));
    await sync(phone);
    await sync(otherPhone);
    expect(await dates(), hasLength(300));
    final newest = otherPhone.select(otherPhone.entries)
      ..where((entry) => entry.date.equals(isoDate(days.last)));
    expect((await newest.getSingle()).note, 'late');
  });

  test('a dropped download leaves what the phone had', () async {
    // The category of the habit of the other phone.
    await deleteCategory(phone, 'health');
    await phone
        .into(phone.actions)
        .insert(habit.copyWith(actionId: 't', categoryId: otherCategoryId));
    await saveEntry(phone, 't', testToday, status: ItemStatus.done);
    await sync(phone);
    await addHabit(otherPhone);
    var left = 1;
    await sync(otherPhone, isCurrent: () => left-- > 0);

    await eraseDownload(otherPhone, 'user-2');
    expect(await dataOwner(otherPhone), testAccount.userId);
    await eraseDownload(otherPhone, testAccount.userId);

    final item = await otherPhone.select(otherPhone.actions).getSingle();
    expect(item.actionId, 'h');
    expect(await otherPhone.select(otherPhone.entries).get(), isEmpty);
    expect(await otherPhone.select(otherPhone.activities).get(), isEmpty);
    expect(await otherPhone.select(otherPhone.categories).get(), hasLength(14));
    expect(await dataOwner(otherPhone), isNull);
  });

  test('a row changed during its push is sent again', () async {
    await addHabit(phone);
    await note(phone, 'first', testToday);
    final rows = await unsentRows(phone);
    await note(phone, 'second', testToday.add(const Duration(hours: 1)));
    await markSent(phone, rows, change: 1);
    expect((await unsentRows(phone)).entries.single.note, 'second');
  });

  test('a push after one of another phone is read back', () async {
    await sync(phone);
    await addHabit(phone);
    // Between the pull and the push of this phone.
    server.beforePush = () async {
      await addHabit(otherPhone);
      await note(otherPhone, 'other', testToday);
      await sync(otherPhone);
    };
    await sync(phone);
    await sync(phone);
    expect((await entryOn(phone)).note, 'other');
  });

  test('refused rows are not sent forever', () async {
    server.sync.refused = 'actions';
    await addHabit(phone);
    await sync(phone);
    expect((await unsentRows(phone)).isEmpty, isTrue);
    expect(requestsTo('/sync/push'), 1);
  });

  test('data given to another account is sent in full', () async {
    await addHabit(phone);
    await sync(phone);
    final otherAccount = Account.fromJson({
      ...testAccount.toJson(),
      'id': 'user-2',
    });
    server = FakeServer();
    await sync(phone, account: otherAccount);
    expect(await dataOwner(phone), 'user-2');
    expect(server.sync.rows('actions'), hasLength(1));
    expect(server.sync.rows('categories'), hasLength(14));
  });

  test('a sync stops at each step once the user logs out', () async {
    await addHabit(phone);
    for (final (steps, pushes) in [(0, 0), (1, 0), (2, 1)]) {
      var left = steps;
      await sync(phone, isCurrent: () => left-- > 0);
      expect(requestsTo('/sync/push'), pushes);
      expect((await unsentRows(phone)).isEmpty, isFalse);
    }
  });

  test('an erased phone has only the default categories', () async {
    await addHabit(phone);
    await saveEntry(phone, 'h', testToday, status: ItemStatus.done);
    await sync(phone);
    expect(await hasOwnData(phone), isTrue);
    await eraseData(phone);
    expect(await hasOwnData(phone), isFalse);
    expect(await dataOwner(phone), isNull);
    expect(await phone.select(phone.categories).get(), hasLength(14));
    await sync(phone);
    expect((await entryOn(phone)).status, ItemStatus.done.name);
  });

  test('a changed category counts as data of the user', () async {
    expect(await hasOwnData(phone), isFalse);
    await deleteCategory(phone, 'health');
    expect(await hasOwnData(phone), isTrue);
  });

  for (final path in ['/sync/pull', '/sync/push']) {
    test('an answer of $path that is no object is a server problem', () async {
      server.answers[path] = Response('[]', 200);
      await expectLater(sync(phone), throwsA(AuthFailure.server));
    });
  }
}
