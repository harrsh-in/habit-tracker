import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/status_style.dart';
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
      expect(streak(log.steps), (current: 3, best: 3));
    });

    test('a fail or a missed day breaks it, a skip does not', () {
      final log = habitLog({
        '2026-12-17': done,
        '2026-12-18': ItemStatus.skipped,
        '2026-12-19': done,
        '2026-12-20': ItemStatus.failed,
        '2026-12-21': done,
      }, start: '2026-12-17');
      expect(streak(log.steps), (current: 1, best: 2));
      final missed = habitLog({'2026-12-20': done}, start: '2026-12-20');
      expect(streak(missed.steps), (current: 0, best: 1));
    });

    test('the label counts days, or periods for some days per period', () {
      final daily = habitLog({});
      expect(stepLabel(daily, 1), '1 day');
      expect(stepLabel(daily, 3), '3 days');
      final weekly = habitLog({}, recurrence: timesPer(2, Period.week));
      expect(stepLabel(weekly, 2), '2 weeks');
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
      expect(streak(log.steps), (current: 2, best: 2));
    });
  });

  test('the score is done out of done and failed, null with neither', () {
    expect(habitScore(habitLog({}, start: '2026-12-22').steps), isNull);
    // December 18 has no mark, so it is failed. Today is open and does not count.
    final log = habitLog({
      '2026-12-19': done,
      '2026-12-20': ItemStatus.skipped,
      '2026-12-21': done,
    }, start: '2026-12-18');
    expect(habitScore(log.steps), (percent: 67, done: 2, total: 3));
  });

  test('the score goes from green to yellow, orange and red', () {
    const colors = AppColors.light;
    for (final (percent, color) in [
      (100, colors.done),
      (75, colors.done),
      (74, colors.yellow),
      (50, colors.yellow),
      (49, colors.orange),
      (25, colors.orange),
      (24, colors.failed),
      (0, colors.failed),
    ]) {
      expect(scoreColor(colors, percent), color, reason: '$percent%');
    }
  });

  group('span', () {
    final log = habitLog({
      '2025-12-31': done,
      '2026-11-29': done,
      '2026-11-30': done,
      '2026-12-01': done,
      '2026-12-08': done,
      '2026-12-20': ItemStatus.failed,
      '2026-12-21': done,
      '2026-12-22': done,
    }, start: '2025-12-30');
    final december = LogSpan(log, Period.month, testToday);
    final year = LogSpan(log, Period.year, testToday);

    test('holds only its own days', () {
      expect((december.title, year.title), ('December 2026', '2026'));
      expect((december.days.length, december.steps.length), (22, 22));
      // The run that began in November is cut at the month.
      expect(streak(december.steps).best, 2);
      expect(streak(year.steps).best, 3);
      expect(statusTotals(december), {
        done: 4,
        ItemStatus.failed: 1,
        ItemStatus.pending: 17,
        ItemStatus.skipped: 0,
      });
    });

    test('bars are the weeks of a month or the months of a year', () {
      expect(doneBars(december), [
        (label: 'W1', value: 1),
        (label: 'W2', value: 1),
        (label: 'W3', value: 0),
        (label: 'W4', value: 2),
        (label: 'W5', value: 0),
      ]);
      expect(
        [for (final bar in doneBars(year)) bar.value],
        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 4],
      );
      expect(doneBars(year).last.label, 'Dec');
    });

    test('a past day with no mark is missed, an open today is not', () {
      expect(december.hasMissedDay, isTrue);
      final fresh = habitLog({}, start: '2026-12-22');
      expect(LogSpan(fresh, Period.month, testToday).hasMissedDay, isFalse);
    });

    test('has no steps when one step is longer than the span', () {
      final yearly = habitLog({}, recurrence: timesPer(9, Period.year));
      expect(LogSpan(yearly, Period.month, testToday).steps, isEmpty);
      expect(LogSpan(yearly, Period.year, testToday).steps.length, 1);
    });
  });
}
