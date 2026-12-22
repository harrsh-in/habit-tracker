import 'dart:math';

import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';

// How much of the old score is kept at each step: an old step loses half of its
// weight after 13 steps. The same idea as the habit score in Loop Habit
// Tracker. A step is a scheduled day, or a whole period for "some days per
// period".
final _keep = pow(0.5, 1 / 13).toDouble();

// 0 to 100. Done pulls the score up, failed pulls it down. Skipped and open
// steps change nothing.
int habitScore(HabitLog log) {
  var score = 0.0;
  for (final step in log.steps) {
    if (step == ItemStatus.done || step == ItemStatus.failed) {
      score = score * _keep + (step == ItemStatus.done ? 1 - _keep : 0);
    }
  }
  return (score * 100).round();
}
