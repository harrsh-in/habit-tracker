import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/status_style.dart';

// Done days this week (Monday first), this month, this year and ever.
({int week, int month, int year, int all}) timesCompleted(HabitLog log) => (
  week: log.doneIn(Period.week, log.today),
  month: log.doneIn(Period.month, log.today),
  year: log.doneIn(Period.year, log.today),
  all: log.results.values.where((status) => status == ItemStatus.done).length,
);

typedef Bar = ({String label, int count});

// Done days for each bar of the bar chart: the weeks of the month of [anchor] (days outside the month are cut off), the 12 months of its year, or every year from the start to today.
List<Bar> doneBars(HabitLog log, Period period, DateTime anchor) {
  switch (period) {
    case Period.week:
      final first = DateTime(anchor.year, anchor.month);
      final next = Period.month.after(first);
      final bars = <Bar>[];
      for (
        var weekStart = Period.week.startOf(first);
        weekStart.isBefore(next);
        weekStart = Period.week.after(weekStart)
      ) {
        final end = Period.week.after(weekStart);
        bars.add((
          label: 'W${bars.length + 1}',
          count: log.doneBetween(
            weekStart.isBefore(first) ? first : weekStart,
            end.isAfter(next) ? next : end,
          ),
        ));
      }
      return bars;
    case Period.month:
      return [
        for (var month = 1; month <= 12; month++)
          (
            label: abbreviate(monthNames[month - 1]),
            count: log.doneBetween(
              DateTime(anchor.year, month),
              DateTime(anchor.year, month + 1),
            ),
          ),
      ];
    case Period.year:
      return [
        for (var year = log.start.year; year <= log.today.year; year++)
          (
            label: '$year',
            count: log.doneBetween(DateTime(year), DateTime(year + 1)),
          ),
      ];
  }
}

// Days of each status from the start to today, for the donut chart.
Map<ItemStatus, int> statusTotals(HabitLog log) {
  final totals = {for (final status in statusNames.keys) status: 0};
  for (final day in log.days) {
    if (log.statusOn(day) case final status? when totals.containsKey(status)) {
      totals.update(status, (count) => count + 1);
    }
  }
  return totals;
}
