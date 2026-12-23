import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/habit/habit_counts.dart';
import 'package:habit_tracker/features/habit/section_panel.dart';
import 'package:habit_tracker/features/habit/status_counts.dart';
import 'package:habit_tracker/features/habit/status_ring.dart';
import 'package:material_ui/material_ui.dart';

// The days of the month or year by status, as a ring and as counts. The middle is the habit score. A recurring task has no score, so it shows the done count, and so does a habit with nothing to score yet.
class ScoreCard extends StatelessWidget {
  const ScoreCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) {
    final log = span.log;
    final isHabit = log.item.kind == ActionKind.habit;
    final totals = statusTotals(span);
    final score = isHabit ? habitScore(span.steps) : null;
    return SectionPanel(
      icon: isHabit ? Icons.emoji_events_outlined : Icons.pie_chart_outline,
      title: isHabit ? 'Habit score' : 'Results',
      child: Column(
        spacing: space16,
        children: [
          Row(
            spacing: space24,
            children: [
              StatusRing(
                totals,
                label: score == null
                    ? '${log.doneBetween(span.first, span.next)}'
                    : '${score.percent}%',
                labelColor: score == null
                    ? null
                    : scoreColor(context.colors, score.percent),
              ),
              Expanded(child: StatusCounts(totals)),
            ],
          ),
          Text(
            [
              score == null
                  ? 'Times completed'
                  : '${score.done} of ${stepLabel(log, score.total)} done.',
              if (score != null && span.hasMissedDay)
                'Past days left pending count as failed.',
            ].join('\n'),
            textAlign: TextAlign.center,
            style: hintStyle.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    );
  }
}
