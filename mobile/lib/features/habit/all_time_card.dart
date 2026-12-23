import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// What does not depend on the chosen month or year: the streaks (habits only) and how many times the item was done.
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
          for (final (label, value, color) in [
            if (log.item.kind == ActionKind.habit) ...[
              (
                'Current streak',
                stepLabel(log, current),
                streakColor(context.colors, current),
              ),
              ('Best streak', stepLabel(log, best), null),
            ],
            ('Times completed', '$doneCount', null),
          ]) ...[
            const Hairline(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: space14),
              child: Row(
                spacing: rowGap,
                children: [
                  Expanded(child: Text(label, style: rowStyle)),
                  Text(value, style: rowStyle.copyWith(color: color)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
