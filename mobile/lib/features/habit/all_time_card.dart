import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/habit_score.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/streak.dart';
import 'package:nudge/features/habit/figure_row.dart';
import 'package:nudge/features/habit/section_panel.dart';

// What does not depend on the chosen month or year: the streaks (habits only), how many times the item was done and the total of a numeric item.
class AllTimeCard extends StatelessWidget {
  const AllTimeCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final (:current, :best) = streak(log.steps);
    final doneCount = log.results.values
        .where((status) => status == ItemStatus.done)
        .length;
    return SectionPanel(
      icon: Icons.history,
      title: 'All time',
      child: Column(
        children: [
          if (log.item.kind == ActionKind.habit) ...[
            FigureRow(
              'Current streak',
              stepLabel(log, current),
              color: streakColor(context.colors, current),
            ),
            FigureRow('Best streak', stepLabel(log, best)),
          ],
          FigureRow(timesCompletedLabel, '$doneCount'),
          if (log.item.target != null)
            FigureRow(
              'Total',
              log.item.amountLabel(
                log.amounts.values.fold(0, (sum, amount) => sum + amount),
              ),
            ),
        ],
      ),
    );
  }
}
