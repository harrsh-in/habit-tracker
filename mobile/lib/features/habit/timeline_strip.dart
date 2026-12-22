import 'package:habit_tracker/core/date_picker/month_header.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/widgets/section_band.dart';
import 'package:habit_tracker/features/habit/timeline_day.dart';
import 'package:material_ui/material_ui.dart';

const _windowDays = 14;

// Two weeks of the habit in a row, a week back and a week ahead of today to
// start with. The arrows move the window by its own length.
class TimelineStrip extends StatefulWidget {
  const TimelineStrip(this.log, {super.key});

  final HabitLog log;

  @override
  State<TimelineStrip> createState() => _TimelineStripState();
}

class _TimelineStripState extends State<TimelineStrip> {
  var _start = DateUtils.addDaysToDate(today(), -_windowDays ~/ 2);

  void _move(int windows) => setState(
    () => _start = DateUtils.addDaysToDate(_start, windows * _windowDays),
  );

  @override
  Widget build(BuildContext context) {
    final end = DateUtils.addDaysToDate(_start, _windowDays - 1);
    final middle = DateUtils.addDaysToDate(_start, _windowDays ~/ 2);
    return SectionBand(
      child: Column(
        spacing: 16,
        children: [
          MonthHeader(
            month: DateTime(middle.year, middle.month),
            onPrevious: _start.isAfter(calendarStart) ? () => _move(-1) : null,
            onNext: end.isBefore(calendarEnd) ? () => _move(1) : null,
          ),
          Row(
            children: [
              for (var i = 0; i < _windowDays; i++)
                Expanded(
                  child: TimelineDay(
                    day: DateUtils.addDaysToDate(_start, i),
                    status: widget.log.statusOn(
                      DateUtils.addDaysToDate(_start, i),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
