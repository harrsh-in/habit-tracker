import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/core/widgets/day_number.dart';

// A weekday over its date, in the color of its status. A day ahead, or one the habit is not on, is faint and cannot be tapped.
class CardDay extends StatelessWidget {
  const CardDay({
    required this.log,
    required this.day,
    required this.onTap,
    super.key,
  });

  final HabitLog log;
  final DateTime day;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canMark = log.canMark(day);
    final isToday = day == log.today;
    final status = log.statusOn(day);
    final style = status == null ? null : statusStyle(colors, status);
    return Column(
      children: [
        Text(
          abbreviate(weekdayNames[day.weekday - 1]),
          // Today is brighter.
          style: captionStyle.copyWith(
            color: isToday ? colors.text : colors.muted,
          ),
        ),
        SizedBox(
          height: dateTileRow,
          child: DateTile(
            onTap: canMark ? () => onTap(day) : null,
            today: isToday,
            fill: style?.fill,
            outline: style?.color,
            textColor: canMark ? null : colors.faint,
            child: DayNumber(day, status),
          ),
        ),
      ],
    );
  }
}
