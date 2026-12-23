import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/status_style.dart';

typedef Bar = ({String label, num value});

// One bar for each month of the year [span] is in. [valueOf] gets the first day of the month and the first day after it.
List<Bar> monthBars(
  LogSpan span,
  num Function(DateTime from, DateTime before) valueOf,
) => [
  for (final (monthIndex, name) in monthNames.indexed)
    (
      label: abbreviate(name),
      value: valueOf(
        DateTime(span.first.year, monthIndex + 1),
        DateTime(span.first.year, monthIndex + 2),
      ),
    ),
];

// Done days for each bar of the bar chart: the 12 months of a year, or the weeks of a month (days outside the month are cut off).
List<Bar> doneBars(LogSpan span) {
  final LogSpan(:log, :first, :next) = span;
  if (span.period == Period.year) return monthBars(span, log.doneBetween);
  final bars = <Bar>[];
  for (
    var weekStart = Period.week.startOf(first);
    weekStart.isBefore(next);
    weekStart = Period.week.after(weekStart)
  ) {
    final end = Period.week.after(weekStart);
    bars.add((
      label: 'W${bars.length + 1}',
      value: log.doneBetween(
        weekStart.isBefore(first) ? first : weekStart,
        end.isAfter(next) ? next : end,
      ),
    ));
  }
  return bars;
}

// Days of each status in the span, up to today. A numeric item cannot be failed or skipped, but it can be in progress.
Map<ItemStatus, int> statusTotals(LogSpan span) {
  final totals = {
    for (final status
        in span.log.item.target == null
            ? statusNames.keys
            : const [
                ItemStatus.pending,
                ItemStatus.inProgress,
                ItemStatus.done,
              ])
      status: 0,
  };
  for (final day in span.days) {
    if (span.log.statusOn(day) case final status?
        when totals.containsKey(status)) {
      totals.update(status, (count) => count + 1);
    }
  }
  return totals;
}
