import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/day/goal_label.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/widgets/meta_chip.dart';

// How far the goal of the period is, green once it is met.
class GoalChip extends StatelessWidget {
  const GoalChip({required this.goal, required this.day, super.key});

  final PeriodGoal goal;
  final DateTime day;

  @override
  Widget build(BuildContext context) => MetaChip(
    goalLabel(goal, day),
    color: goal.done < goal.target ? null : context.colors.done,
  );
}
