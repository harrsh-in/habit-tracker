import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/activities.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';

import 'habit_fixtures.dart';

void main() {
  late AppDatabase database;
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  // The logged changes of the day, the first one on top.
  Future<List<(ItemStatus, double)>> logged() async => [
    for (final activity in (await activitiesOf(
      database,
      'h',
      testToday,
    ).get()).reversed)
      (activity.status, activity.amount),
  ];

  test('every change of the status is logged once, a reset too', () async {
    Future<void> mark(ItemStatus status) =>
        saveEntry(database, 'h', testToday, status: status);
    await resetEntry(database, 'h', testToday);
    await mark(ItemStatus.pending);
    await mark(ItemStatus.done);
    await mark(ItemStatus.done);
    await saveEntry(database, 'h', testToday, note: const Value('good'));
    await mark(ItemStatus.failed);
    await resetEntry(database, 'h', testToday);
    expect(await logged(), [
      (ItemStatus.done, 0),
      (ItemStatus.failed, 0),
      (ItemStatus.pending, 0),
    ]);
  });

  test('every change of the number is logged, for its own day only', () async {
    Future<void> save(double? amount, [DateTime? day]) =>
        saveAmount(database, 'h', day ?? testToday, amount: amount, target: 5);
    await save(3);
    await save(9, DateTime(2026, 12, 21));
    await save(3);
    await save(5);
    await save(null);
    expect(await logged(), [
      (ItemStatus.pending, 3),
      (ItemStatus.done, 5),
      (ItemStatus.pending, 0),
    ]);
  });

  test('a change that cannot be logged is not saved either', () async {
    await database.customStatement('DROP TABLE activities');
    await expectLater(
      saveEntry(database, 'h', testToday, status: ItemStatus.done),
      throwsException,
    );
    expect(await database.select(database.entries).get(), isEmpty);
  });
}
