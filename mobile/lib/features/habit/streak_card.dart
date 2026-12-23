import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The current streak, green while it runs.
class StreakCard extends StatelessWidget {
  const StreakCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final current = streak(log.steps).current;
    return SectionPanel(
      icon: streakIcon,
      title: 'Streak',
      child: Text(
        stepLabel(log, current).toUpperCase(),
        style: titleStyle.copyWith(color: streakColor(context.colors, current)),
      ),
    );
  }
}
