import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/streak.dart';

import 'habit_fixtures.dart';

const done = ItemStatus.done;

void main() {
  group('streak', () {
    test('counts done days, and an open today does not break it', () {
      final log = habitLog({
        '2026-12-15': done,
        '2026-12-16': done,
        '2026-12-17': done,
        '2026-12-19': done,
        '2026-12-20': done,
        '2026-12-21': done,
      }, start: '2026-12-15');
      expect(streak(log), (current: 3, best: 3));
    });

    test('a fail or a missed day breaks it, a skip does not', () {
      final log = habitLog({
        '2026-12-17': done,
        '2026-12-18': ItemStatus.skipped,
        '2026-12-19': done,
        '2026-12-20': ItemStatus.failed,
        '2026-12-21': done,
      }, start: '2026-12-17');
      expect(streak(log), (current: 1, best: 2));
      final missed = habitLog({'2026-12-20': done}, start: '2026-12-20');
      expect(streak(missed), (current: 0, best: 1));
    });

    test('the label counts days, or periods for some days per period', () {
      final daily = habitLog({});
      expect(streakLabel(daily, 1), '1 DAY');
      expect(streakLabel(daily, 3), '3 DAYS');
      final weekly = habitLog({}, recurrence: timesPer(2, Period.week));
      expect(streakLabel(weekly, 2), '2 WEEKS');
    });

    test('some days per period counts periods', () {
      final log = habitLog(
        {
          '2026-12-14': done,
          '2026-12-15': done,
          '2026-12-21': done,
          '2026-12-22': done,
        },
        recurrence: timesPer(2, Period.week),
        start: '2026-12-14',
      );
      expect(streak(log), (current: 2, best: 2));
    });
  });

  group('habit score', () {
    test('starts at 0 and reaches 50 after 13 done days', () {
      expect(habitScore(habitLog({}, start: '2026-12-22')), 0);
      final marks = {for (var day = 10; day <= 22; day++) '2026-12-$day': done};
      expect(habitScore(habitLog(marks, start: '2026-12-10')), 50);
    });

    test('a fail lowers it, a skip leaves it', () {
      final marks = {for (var day = 10; day <= 22; day++) '2026-12-$day': done};
      Map<String, ItemStatus> with20(ItemStatus status) => {
        ...marks,
        '2026-12-20': status,
      };
      int score(ItemStatus status) =>
          habitScore(habitLog(with20(status), start: '2026-12-10'));
      expect(score(ItemStatus.failed), lessThan(score(ItemStatus.skipped)));
      expect(score(ItemStatus.skipped), lessThan(50));
    });
  });

  group('counts', () {
    test('done days this week, month, year and ever', () {
      final log = habitLog({
        '2025-12-31': done,
        '2026-06-01': done,
        '2026-12-05': done,
        '2026-12-21': done,
        '2026-12-22': done,
        '2026-12-23': ItemStatus.failed,
      }, start: '2025-01-01');
      expect(timesCompleted(log), (week: 2, month: 3, year: 4, all: 5));
    });

    test('bars count done days by week, month or year', () {
      final log = habitLog({
        '2025-12-31': done,
        '2026-11-30': done,
        '2026-12-01': done,
        '2026-12-08': done,
        '2026-12-21': done,
        '2026-12-22': done,
        '2026-12-31': done,
      }, start: '2025-03-01');
      List<int> counts(Period period) => [
        for (final bar in doneBars(log, period, DateTime(2026, 12, 22)))
          bar.count,
      ];
      // Weeks are cut at the month: Nov 30 is not in December.
      expect(counts(Period.week), [1, 1, 0, 2, 1]);
      expect(counts(Period.month), [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 5]);
      expect(counts(Period.year), [1, 6]);
      expect(doneBars(log, Period.week, DateTime(2026, 12)).first.label, 'W1');
    });

    test('totals count days of each status up to today', () {
      final log = habitLog({
        '2026-12-20': done,
        '2026-12-21': ItemStatus.failed,
        '2026-12-22': ItemStatus.skipped,
      }, start: '2026-12-19');
      expect(statusTotals(log), {
        done: 1,
        ItemStatus.failed: 1,
        ItemStatus.pending: 1,
        ItemStatus.skipped: 1,
      });
    });
  });
}
