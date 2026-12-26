import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';

// The color of the time of an item on [day] while it waits for a result (user choice): amber when it is near [now], red once it is well past, null while it is far ahead. With a [goal] per period only today is marked, as a single day is never missed.
Color? dueColor(
  AppColors colors, {
  required DateTime day,
  required TimeOfDay time,
  required ItemStatus status,
  required PeriodGoal? goal,
  required DateTime now,
}) {
  if (status != ItemStatus.pending ||
      (goal != null && !DateUtils.isSameDay(day, now))) {
    return null;
  }
  final left = day
      .copyWith(hour: time.hour, minute: time.minute)
      .difference(now);
  if (left.abs() <= dueWindow) return colors.pending;
  return left.isNegative ? colors.failed : null;
}
