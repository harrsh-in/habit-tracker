import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:material_ui/material_ui.dart';

// Most urgent first. Stored as the number, which also sorts the Today list.
const priorities = [1, 2, 3, defaultPriority];

String priorityLabel(int priority) => 'P$priority';

// Null for the default priority, so a color always means a priority was picked (user choice).
Color? priorityColor(AppColors colors, int priority) => switch (priority) {
  1 => colors.failed,
  2 => colors.orange,
  3 => colors.yellow,
  _ => null,
};
