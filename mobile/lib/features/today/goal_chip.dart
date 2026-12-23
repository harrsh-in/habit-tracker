import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/widgets/meta_chip.dart';

// "2 of 3 this week", green once the goal is met. "That week" for a [day] in another one.
class GoalChip extends StatelessWidget {
  const GoalChip({required this.goal, required this.day, super.key});

  final PeriodGoal goal;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final (:done, :target, :period) = goal;
    final isNow = period.startOf(day) == period.startOf(today());
    return MetaChip(
      '$done of $target ${isNow ? 'this' : 'that'} ${period.label.toLowerCase()}',
      color: done < target ? null : context.colors.done,
    );
  }
}
