import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/status_style.dart';

typedef Bar = ({String label, double value});

// The sum of the numbers in each month of the year [span] is in.
List<Bar> monthBars(LogSpan span) => [
  for (final (monthIndex, name) in monthNames.indexed)
    (
      label: abbreviate(name),
      value: span.log.amountBetween(
        DateTime(span.first.year, monthIndex + 1),
        DateTime(span.first.year, monthIndex + 2),
      ),
    ),
];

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
