import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/date_tile.dart';

// The days 1 to [count] of a month with no year, so with no weekdays either: they change every year.
class MonthDaysGrid extends StatelessWidget {
  const MonthDaysGrid({required this.count, required this.onPick, super.key});

  final int count;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: DateTime.daysPerWeek,
      mainAxisExtent: dateTileRow,
    ),
    itemCount: count,
    itemBuilder: (context, dayIndex) => DateTile(
      onTap: () => onPick(dayIndex + 1),
      child: Text('${dayIndex + 1}', style: rowStyle),
    ),
  );
}
