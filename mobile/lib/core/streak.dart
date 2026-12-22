import 'dart:math';

import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';

// "1 DAY", "3 DAYS". For "some days per period" the unit is the period: "2
// WEEKS".
String streakLabel(HabitLog log, int count) {
  final unit = log.recurrence.type == RepeatType.times
      ? log.recurrence.period.label
      : 'day';
  return '$count $unit${count == 1 ? '' : 's'}'.toUpperCase();
}

// Runs of done steps. A fail or a skip breaks the run (product rule). A step
// that is still open (today, or the running period) never breaks it. For "some
// days per period" a step is a whole period, so the numbers count periods.
({int current, int best}) streak(HabitLog log) {
  var run = 0;
  var best = 0;
  for (final step in log.steps) {
    switch (step) {
      case ItemStatus.done:
        best = max(best, ++run);
      case ItemStatus.pending:
        break;
      default:
        run = 0;
    }
  }
  return (current: run, best: best);
}
