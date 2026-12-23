import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// The number inside a day tile. A day in progress has three dots under it, as its color is the same as a pending day.
class DayNumber extends StatelessWidget {
  const DayNumber(this.day, this.status, {super.key});

  final DateTime day;
  final ItemStatus? status;

  @override
  Widget build(BuildContext context) {
    final number = Text(
      '${day.day}',
      style: rowStyle,
      semanticsLabel: dayLabel(day, status),
    );
    if (status != ItemStatus.inProgress) return number;
    final (:icon, :color, fill: _) = statusStyle(
      context.colors,
      ItemStatus.inProgress,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        number,
        Align(
          alignment: Alignment.bottomCenter,
          child: Icon(icon, size: tinyIconSize, color: color),
        ),
      ],
    );
  }
}
