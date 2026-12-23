import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:material_ui/material_ui.dart';

// The 12 months of [year] (3 columns, 4 rows, as tall as [MonthGrid]). [month] is the selected one, null for none. Months outside [firstDate] to [lastDate] have a faint name and cannot be tapped.
class MonthOfYearGrid extends StatelessWidget {
  const MonthOfYearGrid({
    super.key,
    required this.year,
    required this.month,
    required this.firstDate,
    required this.lastDate,
    required this.onPick,
  });

  final int year;
  final int? month;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = today();
    final first = DateTime(firstDate.year, firstDate.month);
    final last = DateTime(lastDate.year, lastDate.month);
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: MonthGrid.height / 4,
      ),
      itemCount: 12,
      itemBuilder: (context, monthIndex) {
        final monthNumber = monthIndex + 1;
        final isEnabled = inRange(DateTime(year, monthNumber), first, last);
        return DateTile(
          selected: monthNumber == month,
          today: now.year == year && now.month == monthNumber,
          textColor: isEnabled ? null : colors.faint,
          onTap: isEnabled ? () => onPick(monthNumber) : null,
          child: Text(abbreviate(monthNames[monthIndex]), style: rowStyle),
        );
      },
    );
  }
}
