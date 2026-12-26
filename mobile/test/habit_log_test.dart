import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/repeat_type.dart';

import 'habit_fixtures.dart';

void main() {
  test('statusOn reads the mark of a day, else pending or upcoming', () {
    final log = HabitLog(habitItem(), [
      entry('2026-12-20', ItemStatus.done),
      entry('2026-12-19', ItemStatus.failed),
      entry('2026-12-18', ItemStatus.skipped),
      entry('2026-12-17', ItemStatus.done, deletedAt: 1),
      entry('2026-12-16', ItemStatus.pending),
    ], testToday);
    final status = {
      for (final day in [20, 19, 18, 17, 16, 22, 23])
        day: log.statusOn(DateTime(2026, 12, day)),
    };
    expect(status, {
      20: ItemStatus.done,
      19: ItemStatus.failed,
      18: ItemStatus.skipped,
      17: ItemStatus.pending,
      16: ItemStatus.pending,
      22: ItemStatus.pending,
      23: ItemStatus.upcoming,
    });
  });

  test(
    'notesIn lists the notes of a month, oldest first, minus reset ones',
    () {
      final log = HabitLog(habitItem(), [
        entry('2026-12-20', ItemStatus.done, note: 'later'),
        entry('2026-12-05', ItemStatus.pending, note: 'first'),
        entry('2026-11-30', ItemStatus.done, note: 'last month'),
        entry('2026-12-10', ItemStatus.done, note: 'gone', deletedAt: 1),
        entry('2026-12-11', ItemStatus.done),
      ], testToday);
      expect(
        [for (final dayNote in log.notesIn(DateTime(2026, 12))) dayNote.note],
        ['first', 'later'],
      );
    },
  );

  test('statusOn is null before the start, after the end and off schedule', () {
    expect(habitLog({}).statusOn(DateTime(2026, 11, 30)), isNull);
    expect(
      habitLog({}, end: '2026-12-10').statusOn(DateTime(2026, 12, 11)),
      isNull,
    );
    expect(
      habitLog(
        {},
        recurrence: const Recurrence(type: RepeatType.weekdays, days: {1}),
      ).statusOn(testToday),
      isNull,
    );
  });

  test('some days per period: only today with the quota unmet is pending', () {
    final today = DateTime(2026, 12, 24);
    HabitLog log(Map<String, ItemStatus> marks) =>
        habitLog(marks, recurrence: timesPer(2, Period.week), today: today);
    final open = log({'2026-12-21': ItemStatus.done});
    final quotaMet = log({
      '2026-12-21': ItemStatus.done,
      '2026-12-22': ItemStatus.done,
    });
    expect(
      (
        open.statusOn(today),
        open.statusOn(DateTime(2026, 12, 23)),
        quotaMet.statusOn(today),
      ),
      (ItemStatus.pending, null, null),
    );
  });

  test('marks before the start or off the schedule do not count', () {
    final log = habitLog({
      '2026-11-30': ItemStatus.done,
      '2026-12-21': ItemStatus.done,
    }, recurrence: const Recurrence(type: RepeatType.weekdays, days: {2}));
    expect(log.results, isEmpty);
  });

  test('days run from the start to today, or to an earlier end date', () {
    expect(habitLog({}, start: '2026-12-20').days.length, 3);
    expect(habitLog({}, start: '2026-12-20', end: '2026-12-21').days.length, 2);
  });

  test('a day step is a mark, an open today, or a failed past day', () {
    final log = habitLog({
      '2026-12-20': ItemStatus.skipped,
      '2026-12-21': ItemStatus.done,
    }, start: '2026-12-19');
    expect(log.steps.map((step) => step.status), [
      ItemStatus.failed,
      ItemStatus.skipped,
      ItemStatus.done,
      ItemStatus.pending,
    ]);
  });

  test('a period never needs more days than the habit is on in it', () {
    ItemStatus firstStep(
      List<int> doneDays,
      Recurrence recurrence, {
      required String start,
      String? end,
    }) => habitLog(
      {for (final day in doneDays) isoDate(DateTime(2026, 11, day)): .done},
      start: start,
      end: end,
      recurrence: recurrence,
    ).steps.first.status;
    final fivePerWeek = timesPer(5, Period.week);

    // The 15th is a Sunday, the only day left in its week.
    expect(firstStep([15], fivePerWeek, start: '2026-11-15'), ItemStatus.done);
    expect(firstStep([], fivePerWeek, start: '2026-11-15'), ItemStatus.failed);
    // Ends on a Tuesday.
    expect(
      firstStep([16, 17], fivePerWeek, start: '2026-11-16', end: '2026-11-17'),
      ItemStatus.done,
    );
    expect(
      firstStep(
        [for (var day = 1; day <= 30; day++) day],
        timesPer(31, Period.month),
        start: '2026-11-01',
      ),
      ItemStatus.done,
    );
  });

  test('a period step is done when the quota is met, then open or failed', () {
    final log = habitLog({
      '2026-12-08': ItemStatus.done,
      '2026-12-14': ItemStatus.done,
      '2026-12-15': ItemStatus.done,
      '2026-12-21': ItemStatus.done,
    }, recurrence: timesPer(2, Period.week));
    // The first week starts before the habit, so its day is the start of the habit.
    expect(log.steps, [
      (day: DateTime(2026, 12), status: ItemStatus.failed),
      (day: DateTime(2026, 12, 7), status: ItemStatus.failed),
      (day: DateTime(2026, 12, 14), status: ItemStatus.done),
      (day: DateTime(2026, 12, 21), status: ItemStatus.pending),
    ]);
  });
}
