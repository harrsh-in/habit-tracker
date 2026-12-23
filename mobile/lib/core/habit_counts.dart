import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/status_style.dart';

typedef Bar = ({String label, int count});

// Done days for each bar of the bar chart: the 12 months of a year, or the weeks of a month (days outside the month are cut off).
List<Bar> doneBars(LogSpan span) {
  final LogSpan(:log, :first, :next) = span;
  if (span.period == Period.year) {
    return [
      for (final (monthIndex, name) in monthNames.indexed)
        (
          label: abbreviate(name),
          count: log.doneIn(Period.month, DateTime(first.year, monthIndex + 1)),
        ),
    ];
  }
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
}

// Days of each status in the span, up to today.
Map<ItemStatus, int> statusTotals(LogSpan span) {
  final totals = {for (final status in statusNames.keys) status: 0};
  for (final day in span.days) {
    if (span.log.statusOn(day) case final status?
        when totals.containsKey(status)) {
      totals.update(status, (count) => count + 1);
    }
  }
  return totals;
}
