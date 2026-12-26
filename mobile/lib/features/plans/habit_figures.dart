import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_score.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/streak.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/plans/card_figure.dart';

// The numbers at the foot of a card, the same as Statistics shows for that month (user choice). A habit has its current streak and its score, with no score until a day of the month counts. A recurring task has neither, only the times it was completed. An item that has not started says when it does, and a month ahead has no numbers.
class HabitFigures extends StatelessWidget {
  const HabitFigures(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) {
    const scoreIcon = Icons.check_circle_outline;
    final colors = context.colors;
    final log = span.log;
    final hasStarted = !log.start.isAfter(log.today);
    final hasNumbers = hasStarted && !span.first.isAfter(log.today);
    final isRecurring = log.item.kind == ActionKind.recurring;
    final current = streak(log.steps).current;
    final score = habitScore(span.steps);
    return Wrap(
      spacing: space12,
      children: [
        if (!hasStarted)
          Text(
            startsOn(log.start, log.today),
            style: labelStyle.copyWith(color: colors.muted),
          ),
        if (hasNumbers && isRecurring)
          CardFigure(
            icon: scoreIcon,
            name: timesCompletedLabel,
            value: '${log.doneBetween(span.first, span.next)}',
          ),
        if (hasNumbers && !isRecurring) ...[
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
        ],
      ],
    );
  }
}
