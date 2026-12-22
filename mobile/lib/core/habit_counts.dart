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
  all: log.results.values.where((s) => s == ItemStatus.done).length,
);

typedef Bar = ({String label, int count});

// Done days for each bar of the bar chart: the weeks of the month of [anchor]
// (days outside the month are cut off), the 12 months of its year, or every year
// from the start to today.
List<Bar> doneBars(HabitLog log, Period period, DateTime anchor) {
  switch (period) {
    case Period.week:
      final first = DateTime(anchor.year, anchor.month);
      final next = Period.month.after(first);
      final bars = <Bar>[];
      for (
        var s = Period.week.startOf(first);
        s.isBefore(next);
        s = Period.week.after(s)
      ) {
        final end = Period.week.after(s);
        bars.add((
          label: 'W${bars.length + 1}',
          count: log.doneBetween(
            s.isBefore(first) ? first : s,
            end.isAfter(next) ? next : end,
          ),
        ));
      }
      return bars;
    case Period.month:
      return [
        for (var m = 1; m <= 12; m++)
          (
            label: abbreviate(monthNames[m - 1]),
            count: log.doneBetween(
              DateTime(anchor.year, m),
              DateTime(anchor.year, m + 1),
            ),
          ),
      ];
    case Period.year:
      return [
        for (var y = log.start.year; y <= log.today.year; y++)
          (label: '$y', count: log.doneBetween(DateTime(y), DateTime(y + 1))),
      ];
  }
}

// Days of each status from the start to today, for the donut chart.
Map<ItemStatus, int> statusTotals(HabitLog log) {
  final totals = {for (final s in statusNames.keys) s: 0};
  for (final d in log.days) {
    final s = log.statusOn(d);
    if (totals.containsKey(s)) totals[s!] = totals[s]! + 1;
  }
  return totals;
}
