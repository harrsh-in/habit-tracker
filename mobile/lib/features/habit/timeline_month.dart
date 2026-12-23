import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/widgets/month_row.dart';
import 'package:nudge/features/habit/timeline_day.dart';

// The days of [month] on one axis, with today in the middle.
class TimelineMonth extends StatelessWidget {
  const TimelineMonth({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context) => MonthRow(
    month: month,
    focusDay: log.today,
    extent: 36,
    anchor: 0.5,
    dayBuilder: (day) => TimelineDay(
      day: day,
      today: day == log.today,
      status: log.statusOn(day),
    ),
  );
}
