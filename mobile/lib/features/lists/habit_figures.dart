import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/features/lists/card_figure.dart';
import 'package:material_ui/material_ui.dart';

// The numbers at the foot of a card, the same as Statistics shows for that month (user choice). A habit has its current streak and its score, with no score until a day of the month counts. A recurring task has neither, only the times it was completed.
List<Widget> habitFigures(AppColors colors, LogSpan span) {
  const scoreIcon = Icons.check_circle_outline;
  final log = span.log;
  if (log.item.kind == ActionKind.recurring) {
    return [
      CardFigure(
        icon: scoreIcon,
        name: 'Times completed',
        value: '${log.doneBetween(span.first, span.next)}',
      ),
    ];
  }
  final current = streak(log.steps).current;
  final score = habitScore(span.steps);
  return [
    CardFigure(
      icon: streakIcon,
      name: 'Streak',
      value: '$current',
      color: streakColor(colors, current),
    ),
    if (score != null)
      CardFigure(
        icon: scoreIcon,
        name: 'Habit score',
        value: '${score.percent}%',
        color: scoreColor(colors, score.percent),
      ),
  ];
}
