import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:material_ui/material_ui.dart';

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
    final canMark = log.isOn(day) && !day.isAfter(log.today);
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
            child: Text(
              '${day.day}',
              style: rowStyle,
              semanticsLabel: dayLabel(day, status),
            ),
          ),
        ),
      ],
    );
  }
}
