import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/text_styles.dart';

// The number inside a day tile. The status is only a color there, so a screen reader hears it with the number.
class DayNumber extends StatelessWidget {
  const DayNumber(this.day, this.status, {super.key});

  final DateTime day;
  final ItemStatus? status;

  @override
  Widget build(BuildContext context) => Text(
    '${day.day}',
    style: rowStyle,
    semanticsLabel: dayLabel(day, status),
  );
}
