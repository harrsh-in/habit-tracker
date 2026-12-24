import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_score.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/streak.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/plans/card_figure.dart';

// The numbers at the foot of a card, the same as Statistics shows for that month (user choice). A habit has its current streak and its score, with no score until a day of the month counts. A recurring task has neither, only the times it was completed. An item that has not started says when it does, and a month ahead has no numbers.
List<Widget> habitFigures(AppColors colors, LogSpan span) {
  const scoreIcon = Icons.check_circle_outline;
  final log = span.log;
  if (log.start.isAfter(log.today)) {
    return [
      Text(
        startsOn(log.start, log.today),
        style: labelStyle.copyWith(color: colors.muted),
      ),
    ];
  }
  if (span.first.isAfter(log.today)) return const [];
  if (log.item.kind == ActionKind.recurring) {
    return [
      CardFigure(
        icon: scoreIcon,
        name: timesCompletedLabel,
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
        name: habitScoreLabel,
        value: '${score.percent}%',
        color: scoreColor(colors, score.percent),
      ),
  ];
}
