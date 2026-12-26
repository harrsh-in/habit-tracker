import 'dart:math';

import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/status_style.dart';

typedef Bar = ({String label, double value});

// How many times the item was done.
int timesDone(HabitLog log) =>
    log.results.values.where((status) => status == ItemStatus.done).length;

// Every number of a numeric item, added up.
double totalAmount(HabitLog log) =>
    log.amounts.values.fold(0, (sum, amount) => sum + amount);

// The largest number of a day in [month], 0 with none.
double bestAmount(HabitLog log, DateTime month) => [
  for (final MapEntry(key: date, value: amount) in log.amounts.entries)
    if (DateUtils.isSameMonth(DateTime.parse(date), month)) amount,
].fold(0, max);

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

// Days of each status in the span, up to today. Today counts only once it has a result (user choice).
Map<ItemStatus, int> statusTotals(LogSpan span) {
  final totals = {for (final status in statusNames.keys) status: 0};
  for (final day in span.days) {
    if (span.log.statusOn(day) case final status?
        when day != span.log.today || status != ItemStatus.pending) {
      totals.update(status, (count) => count + 1);
    }
  }
  return totals;
}
