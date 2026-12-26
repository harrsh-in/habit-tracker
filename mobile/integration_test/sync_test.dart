import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Client;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' hide Column, Table;
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/features/account/account_field.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:nudge/main.dart' as app;

import 'pump_until.dart';

// Made by scripts/e2e.sh, which runs this test.
const _email = String.fromEnvironment('E2E_EMAIL');
const _password = String.fromEnvironment('E2E_PASSWORD');

// The token that the test keys of Cloudflare accept (api/scripts/run-local.sh). The app on the phone gets its own from the page.
const _check = 'XXXX.DUMMY.TOKEN.XXXX';

const _habitCount = 20;
const _dayCount = 365;

// A second phone of the same user: its own database and the sync of the app, with no screens.
class _OtherPhone {
  _OtherPhone(this._account);

  static Future<_OtherPhone> logIn() async => _OtherPhone(
    await AuthApi(_client)
        .logIn(email: _email, password: _password, check: _check),
  );

  static final _client = Client();
  final Account _account;
  final database = AppDatabase(NativeDatabase.memory());

  Future<void> sync() =>
      syncData(database, SyncApi(_client), _account, isCurrent: () => true);
}

Future<void> _addHabit(
  AppDatabase database,
  String title, {
  Recurrence recurrence = const Recurrence(),
  double? target,
}) => saveAction(
  database,
  title: title,
  kind: ActionKind.habit,
  start: DateUtils.addDaysToDate(today(), -_dayCount),
  priority: defaultPriority,
  categoryId: 'study',
  recurrence: recurrence,
  target: target,
  unit: target == null ? null : 'km',
);

// Marks every one of the last [_dayCount] days of each habit in [database].
Future<void> _addHistory(AppDatabase database) =>
    database.transaction(() async {
      const target = 2.5;
      const rules = [
        Recurrence(),
        Recurrence(type: RepeatType.weekdays, days: {1, 3, 5}),
        Recurrence(type: RepeatType.monthDates, days: {1, 15, lastDay}),
        Recurrence(type: RepeatType.times, count: 3, period: Period.month),
      ];
      for (var index = 0; index < _habitCount; index++) {
        await _addHabit(
          database,
          'Habit $index 👩‍💻',
          recurrence: rules[index % rules.length],
          target: index.isEven ? target : null,
        );
      }
      final added = await (database.select(
        database.actions,
      )..where((action) => action.title.like('Habit %'))).get();
      for (final item in added) {
        for (var offset = -_dayCount; offset < 0; offset++) {
          final day = DateUtils.addDaysToDate(today(), offset);
          await (item.target == null
              ? saveEntry(database, item.actionId, day, status: ItemStatus.done)
              : saveAmount(
                  database,
                  item.actionId,
                  day,
                  amount: -offset / 7,
                  target: target,
                ));
        }
      }
    });

// Every synced row, without the time it was sent. The server can change the order inside a repeat rule, not its meaning.
Future<Map<String, Map<String, Object?>>> _rowsOf(AppDatabase database) async {
  Iterable<Map<String, Object?>> plain(List<DataClass> rows) => [
    for (final row in rows)
      {
        for (final MapEntry(:key, :value) in row.toJson().entries)
          if (key != 'syncedAt')
            key: key == 'recurrenceRule' && value is String
                ? jsonDecode(value)
                : value,
      },
  ];
  return {
    for (final row in plain(await database.select(database.categories).get()))
      'category ${row['categoryId']}': row,
    for (final row in plain(await database.select(database.actions).get()))
      'action ${row['actionId']}': row,
    for (final row in plain(await database.select(database.entries).get()))
      'entry ${row['actionId']} ${row['date']}': row,
    for (final row in plain(await database.select(database.activities).get()))
      'activity ${row['activityId']}': row,
  };
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a login keeps two phones the same, and a logout empties this one',
    (tester) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

      Future<void> waitFor(Finder finder, {int seconds = 30}) async {
        await pumpUntil(
          tester,
          () => finder.evaluate().isNotEmpty,
          seconds: seconds,
        );
        expect(finder, findsOneWidget);
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      // A long page builds only the rows on the screen. The first list is the page, the others are its text fields.
      Future<void> scrollTo(String label, {bool isAbove = false}) =>
          tester.scrollUntilVisible(
            find.text(label),
            isAbove ? -200 : 200,
            scrollable: find.byType(Scrollable).first,
          );

      Finder field(String label) => find.descendant(
        of: find.widgetWithText(AccountField, label),
        matching: find.byType(TextField),
      );
      Finder inDialog(Finder finder) =>
          find.descendant(of: find.byType(DialogFrame), matching: finder);

      Future<void> logIn() async {
        await tap(find.text('Log in'));
        await tester.enterText(field('Email'), _email);
        await tester.enterText(field('Password'), _password);
        // The button comes once the security check of Cloudflare is passed.
        final button = find.widgetWithText(FilledButton, 'Log in');
        await waitFor(button);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        // It turns until the login is done, also behind the question about the data, so the page does not settle.
        await tester.tap(button);
      }

      // The app syncs on its own, so this only waits until it is done.
      Future<void> syncNow() async {
        final container = ProviderScope.containerOf(
          tester.element(find.byType(app.NudgeApp)),
        );
        await container.read(syncProvider.notifier).sync();
        await tester.pumpAndSettle();
        expect(container.read(syncProvider), isNull);
      }

      // Answered before, so the question about usage data does not cover the app.
      final settings = ProviderContainer();
      await settings
          .read(consentProvider.notifier)
          .setConsent(isGranted: false);
      settings.dispose();
      await app.main();
      await tester.pumpAndSettle();
      final database = ProviderScope.containerOf(
        tester.element(find.byType(app.NudgeApp)),
      ).read(databaseProvider);

      // What is on the phone before the login goes to the account.
      await _addHabit(database, 'Read');
      await tap(find.text('Settings'));
      await logIn();
      await waitFor(find.text('Add to account'));
      // The dialog has to be open in full before it takes a tap.
      await pumpUntil(tester, () => false, seconds: 1);
      await tester.tap(find.text('Add to account'));
      await waitFor(find.text('Account details'));
      await syncNow();

      final otherPhone = await _OtherPhone.logIn();
      await otherPhone.sync();
      final habit = await otherPhone.database
          .select(otherPhone.database.actions)
          .getSingle();
      expect(habit.title, 'Read');

      // A mark on one phone shows on the other.
      await saveEntry(
        otherPhone.database,
        habit.actionId,
        today(),
        status: ItemStatus.done,
        note: const Value('From the other phone'),
      );
      await otherPhone.sync();
      await syncNow();
      final entry = await database.select(database.entries).getSingle();
      expect(
        (entry.status, entry.note),
        (ItemStatus.done, 'From the other phone'),
      );

      // A year of data, in many pages.
      await _addHistory(otherPhone.database);
      await otherPhone.sync();
      await syncNow();
      final rows = await _rowsOf(otherPhone.database);
      expect(rows.length, greaterThan(2 * _habitCount * (_dayCount - 1)));
      expect(await _rowsOf(database), rows);

      // A logout leaves nothing here, and the next login brings all of it back.
      await scrollTo('Log out');
      await tap(find.text('Log out'));
      await waitFor(find.text('Log out?'));
      await tap(inDialog(find.text('Log out')));
      await pumpUntil(tester, () => find.text('Log out').evaluate().isEmpty);
      await scrollTo('Log in', isAbove: true);
      expect(await database.select(database.actions).get(), isEmpty);
      expect(await database.select(database.activities).get(), isEmpty);
      await logIn();
      await waitFor(find.text('Account details'), seconds: 60);
      await syncNow();
      expect(await _rowsOf(database), rows);

      // Deleting the account ends the login of the other phone too.
      await tap(find.text('Account details'));
      await scrollTo('Delete account');
      await tap(find.text('Delete account'));
      await tester.enterText(inDialog(find.byType(TextField)), _password);
      await tap(inDialog(find.text('Delete')));
      await waitFor(find.text('Log in'));
      await expectLater(otherPhone.sync(), throwsA(AuthFailure.loggedOut));
      expect(await database.select(database.actions).get(), isNotEmpty);
      await otherPhone.database.close();
    },
    skip: _email.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
