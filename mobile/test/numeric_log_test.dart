import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/notifications/open_days.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:habit_tracker/features/habit/habit_counts.dart';

import 'habit_fixtures.dart';

void main() {
  test('numbers are short, with no zeros at the end', () {
    for (final (value, text) in [
      (0, '0'),
      (10, '10'),
      (2.5, '2.5'),
      (0.1 + 0.2, '0.3'),
      (3336.666, '3336.67'),
    ]) {
      expect(formatNumber(value), text);
    }
    for (final (value, text) in [
      (950, '950'),
      (10010, '10K'),
      (1250, '1.3K'),
      (999949, '999.9K'),
      (999999, '1M'),
      (1200000, '1.2M'),
    ]) {
      expect(compactNumber(value), text);
    }
  });

  group('entries', () {
    late AppDatabase database;
    setUp(() => database = AppDatabase(NativeDatabase.memory()));
    tearDown(() => database.close());

    Future<Entry> entryOf(DateTime day) => (database.select(
      database.entries,
    )..where((entry) => entry.date.equals(isoDate(day)))).getSingle();

    Future<void> save(double? amount, {DateTime? day}) =>
        saveAmount(database, 'h', day ?? testToday, amount: amount, target: 5);

    test('the number decides the status, and an edit decides again', () async {
      for (final (amount, status) in [
        (3.0, ItemStatus.pending),
        (5.0, ItemStatus.done),
        (7.5, ItemStatus.done),
        (4.99, ItemStatus.pending),
        (0.0, ItemStatus.pending),
        (null, ItemStatus.pending),
      ]) {
        await save(amount);
        final entry = await entryOf(testToday);
        expect(
          (entry.amount, entry.status, entry.target),
          (amount, status.name, amount == null ? null : 5),
        );
      }
    });

    test('a note and a number do not clear each other, a reset does', () async {
      await save(3);
      await saveEntry(database, 'h', testToday, note: const Value('slow'));
      await save(4);
      final saved = await entryOf(testToday);
      expect((saved.amount, saved.note), (4, 'slow'));

      await resetEntry(database, 'h', testToday);
      final reset = await entryOf(testToday);
      expect((reset.amount, reset.target, reset.note), (null, null, null));
      expect(ItemStatus.resultOf(reset, testToday), isNull);
    });

    test('a new target judges today again, but no older day', () async {
      final yesterday = today().subtract(const Duration(hours: 12));
      await database.into(database.actions).insert(habitItem(target: 5));
      await save(4, day: yesterday);

      Future<void> setTarget(double target) => saveAction(
        database,
        actionId: 'h',
        title: 'Read',
        kind: habitItem().kind,
        start: testToday,
        priority: 4,
        categoryId: 'health',
        recurrence: const Recurrence(),
        target: target,
        unit: 'km',
      );
      // Nothing is entered today, so nothing is added.
      await setTarget(6);
      expect(await database.select(database.entries).get(), hasLength(1));

      await save(4, day: today());
      for (final (target, status) in [
        (3.0, ItemStatus.done),
        (8.0, ItemStatus.pending),
      ]) {
        await setTarget(target);
        final entry = await entryOf(today());
        expect((entry.status, entry.target), (status.name, target));
      }
      final old = await entryOf(yesterday);
      expect((old.status, old.target), (ItemStatus.pending.name, 5));

      await saveEntry(database, 'h', today(), status: ItemStatus.skipped);
      await setTarget(3);
      expect((await entryOf(today())).status, ItemStatus.skipped.name);
    });
  });

  group('log', () {
    // Saturday the 19th has no number.
    final log = numericLog({'2026-12-20': 5, '2026-12-21': 2, '2026-12-22': 1});

    test('a number below the target is failed once past, open today', () {
      expect(log.steps.map((step) => step.status), [
        ItemStatus.failed,
        ItemStatus.done,
        ItemStatus.failed,
        ItemStatus.pending,
      ]);
      expect(streak(log.steps), (current: 0, best: 1));
      expect(log.statusOn(DateTime(2026, 12, 21)), ItemStatus.failed);
      expect(log.statusOn(testToday), ItemStatus.pending);
      expect(log.isOpenOn(testToday), isTrue);
    });

    test('a day stored as in progress by an older version is failed', () {
      final old = entry(
        '2026-12-21',
        ItemStatus.pending,
      ).copyWith(status: 'inProgress', amount: const Value(2));
      expect(ItemStatus.resultOf(old, testToday), ItemStatus.failed);
    });

    test('every number counts in the total, over all scheduled days', () {
      final span = LogSpan(log, Period.month, testToday);
      expect((span.total, span.dailyAverage), (8, 2));
      expect(span.hasMissedDay, isTrue);
      expect(statusTotals(span), {
        ItemStatus.pending: 1,
        ItemStatus.done: 1,
        ItemStatus.failed: 1,
        ItemStatus.skipped: 0,
      });
      expect(monthBars(span).last, (label: 'Dec', value: 8));

      final LogSpan(previous: before) = span;
      expect(
        (before.title, before.total, before.dailyAverage),
        ('November 2026', 0, null),
      );
    });

    test('a met week needs no reminder on a day below the target', () {
      final weekly = numericLog({
        '2026-12-21': 5,
        '2026-12-22': 1,
      }, recurrence: timesPer(1, Period.week));
      expect(weekly.isOpenOn(testToday), isFalse);
      expect(LogSpan(weekly, Period.month, testToday).hasMissedDay, isFalse);
    });
  });
}
