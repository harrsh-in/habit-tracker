import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// How many times the habit was done this week, this month, this year and ever.
class CompletedCard extends StatelessWidget {
  const CompletedCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final counts = timesCompleted(log);
    return SectionPanel(
      icon: Icons.check_circle_outline,
      title: 'Times completed',
      child: Column(
        children: [
          for (final (label, count) in [
            ('This week', counts.week),
            ('This month', counts.month),
            ('This year', counts.year),
            ('All', counts.all),
          ]) ...[
            const Hairline(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: space14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: rowStyle),
                  Text('$count', style: rowStyle),
                ],
              ),
            ),
          ],
          const Hairline(),
        ],
      ),
    );
  }
}
