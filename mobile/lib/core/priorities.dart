import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';

// Most urgent first. Stored as the number, which also sorts the Today list.
const priorities = [1, 2, 3, defaultPriority];

String priorityLabel(int priority) => 'P$priority';

// "Habit | P1". The default priority is not named.
String kindLabel(ActionItem item) => [
  item.kind.label,
  if (item.priority != defaultPriority) priorityLabel(item.priority),
].join(' | ');

// Null for the default priority, so a color always means a priority was picked (user choice).
Color? priorityColor(AppColors colors, int priority) => switch (priority) {
  1 => colors.failed,
  2 => colors.orange,
  3 => colors.pending,
  _ => null,
};
