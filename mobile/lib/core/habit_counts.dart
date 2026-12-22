import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';

// Done days this week (Monday first), this month, this year and ever.
({int week, int month, int year, int all}) timesCompleted(HabitLog log) => (
  week: log.doneIn(Period.week, log.today),
  month: log.doneIn(Period.month, log.today),
  year: log.doneIn(Period.year, log.today),
  all: log.results.values.where((s) => s == ItemStatus.done).length,
);

// Days of each status from the start to today, for the donut chart.
Map<ItemStatus, int> statusTotals(HabitLog log) {
  final totals = {
    for (final s in [
      ItemStatus.done,
      ItemStatus.failed,
      ItemStatus.pending,
      ItemStatus.skipped,
    ])
      s: 0,
  };
  for (final d in log.days) {
    final s = log.statusOn(d);
    if (totals.containsKey(s)) totals[s!] = totals[s]! + 1;
  }
  return totals;
}
