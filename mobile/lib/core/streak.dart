import 'dart:math';

import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';

// "1 day", "3 days". For "some days per period" the unit is the period: "2 weeks".
String stepLabel(HabitLog log, int count) {
  final unit = log.isByPeriod
      ? log.recurrence.period.label.toLowerCase()
      : 'day';
  return '$count $unit${count == 1 ? '' : 's'}';
}

// Runs of done steps. A fail, or a past day with no mark, breaks the run. A skip, or a step that is still open (today, or the running period), neither adds to it nor breaks it (user choice). For "some days per period" a step is a whole period, so the numbers count periods.
({int current, int best}) streak(List<HabitStep> steps) {
  var run = 0;
  var best = 0;
  for (final step in steps) {
    switch (step.status) {
      case ItemStatus.done:
        best = max(best, ++run);
      case ItemStatus.pending || ItemStatus.skipped:
        break;
      default:
        run = 0;
    }
  }
  return (current: run, best: best);
}
