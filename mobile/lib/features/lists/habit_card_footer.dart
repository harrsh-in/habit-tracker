import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/open_item.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/features/lists/card_figure.dart';
import 'package:material_ui/material_ui.dart';

// The foot of a habit card: the current streak and the score of [month], then an icon for each tab of the habit screen. The tabs open on [month] too, so both screens show the same score (user choice). No score shows until a day of the month counts.
class HabitCardFooter extends StatelessWidget {
  const HabitCardFooter({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final current = streak(log.steps).current;
    final score = habitScore(LogSpan(log, Period.month, month).steps);
    return Padding(
      padding: const EdgeInsets.fromLTRB(space16, space4, space4, space4),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: space12,
              children: [
                CardFigure(
                  icon: streakIcon,
                  name: 'Streak',
                  value: '$current',
                  color: streakColor(context.colors, current),
                ),
                if (score != null)
                  CardFigure(
                    icon: Icons.check_circle_outline,
                    name: 'Habit score',
                    value: '${score.percent}%',
                    color: scoreColor(context.colors, score.percent),
                  ),
              ],
            ),
          ),
          for (final tab in HabitTab.values)
            IconButton(
              tooltip: tab.label,
              icon: Icon(tab.icon, size: rowIconSize),
              onPressed: () =>
                  openItem(GoRouter.of(context), log.item, tab, month: month),
            ),
        ],
      ),
    );
  }
}
