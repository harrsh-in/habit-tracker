import 'dart:math';

import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/features/habit/timeline_day.dart';
import 'package:material_ui/material_ui.dart';

const _extent = 36.0;

// Every day of [month] in a row that scrolls sideways. It opens with today in the middle, or as near as the ends of the month allow; other months open at their first day.
class TimelineMonth extends StatefulWidget {
  const TimelineMonth({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  State<TimelineMonth> createState() => _TimelineMonthState();
}

class _TimelineMonthState extends State<TimelineMonth> {
  // Made on the first layout, when the width is known.
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime(:year, :month) = widget.month;
    final count = DateUtils.getDaysInMonth(year, month);
    final now = widget.log.today;
    final index = DateUtils.isSameMonth(now, widget.month) ? now.day - 1 : 0;
    Widget cell(DateTime day) => SizedBox(
      width: _extent,
      child: TimelineDay(
        day: day,
        today: day == now,
        status: widget.log.statusOn(day),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: _controller ??= ScrollController(
          initialScrollOffset: max(
            0.0,
            min(
              (index + 0.5) * _extent - constraints.maxWidth / 2,
              count * _extent - constraints.maxWidth,
            ),
          ),
        ),
        child: Row(
          // The outline makes today taller. Lined up at the top, the axis stays one straight line.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var day = 1; day <= count; day++)
              cell(DateTime(year, month, day)),
          ],
        ),
      ),
    );
  }
}
