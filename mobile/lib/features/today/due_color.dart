import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/limits.dart';

// The color of a time that still waits for a result (user choice): amber when it is near [now], red once it is well past, null while it is far ahead. Only today is marked, so an old day is not full of red.
Color? dueColor(AppColors colors, DateTime due, DateTime now) {
  if (!DateUtils.isSameDay(due, now)) return null;
  final left = due.difference(now);
  if (left.abs() <= dueWindow) return colors.pending;
  return left.isNegative ? colors.failed : null;
}
