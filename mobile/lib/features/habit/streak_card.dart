import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

class StreakCard extends StatelessWidget {
  const StreakCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) => SectionPanel(
    icon: Icons.link,
    title: 'Streak',
    child: Text(
      streakLabel(log, streak(log).current),
      style: titleStyle.copyWith(color: context.colors.highlight),
    ),
  );
}
