import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';

// The same names on Plans and in Statistics.
const habitScoreLabel = 'Habit score';
const timesCompletedLabel = 'Times completed';

// The share of done steps, as a percent, with the counts behind it. Skipped and open steps are left out (user choice). Null when no step counts yet.
({int percent, int done, int total})? habitScore(List<HabitStep> steps) {
  int count(ItemStatus status) =>
      steps.where((step) => step.status == status).length;
  final done = count(ItemStatus.done);
  final total = done + count(ItemStatus.failed);
  return total == 0
      ? null
      : (percent: (done / total * 100).round(), done: done, total: total);
}
