import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';

// "2 of 3 this week". "That week" for a [day] in another one.
String goalLabel(PeriodGoal goal, DateTime day) {
  final (:done, :target, :period) = goal;
  final isNow = period.startOf(day) == period.startOf(today());
  return '$done of $target ${isNow ? 'this' : 'that'} ${period.label.toLowerCase()}';
}
