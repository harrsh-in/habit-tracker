import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/date_picker/month_of_year_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/arrow_header.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/sheet_footer.dart';
import 'package:habit_tracker/core/widgets/swipe_steps.dart';
import 'package:habit_tracker/features/create/month_days_grid.dart';
import 'package:material_ui/material_ui.dart';

// The date repeats every year, so no year is shown. A leap year gives February its 29 days.
const _year = 2024;

// Picks a month, then a day, with the look and steps of the date sheet. Returns a [yearlyDate], or null on CLOSE.
Future<int?> showYearDateSheet(BuildContext context) =>
    showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const _YearDateSheet(),
    );

class _YearDateSheet extends StatefulWidget {
  const _YearDateSheet();

  @override
  State<_YearDateSheet> createState() => _YearDateSheetState();
}

class _YearDateSheetState extends State<_YearDateSheet> {
  // Null until a month is picked.
  int? _month;
  var _isPickingMonth = true;

  void _show(int month) => setState(() {
    _month = month;
    _isPickingMonth = false;
  });

  // An arrow or a swipe, one month back (-1) or forward (1). Null over the months and at the ends of the year.
  VoidCallback? _step(int by) {
    final month = _month;
    if (month == null || _isPickingMonth) return null;
    final target = month + by;
    return target >= DateTime.january && target <= DateTime.december
        ? () => _show(target)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final month = _month;
    final (header, grid) = month == null || _isPickingMonth
        ? (
            // As tall as the header with arrows, so the sheet does not jump.
            const Padding(
              padding: EdgeInsets.symmetric(vertical: space14),
              child: Text('Month', style: headingStyle),
            ),
            MonthOfYearGrid(
              year: _year,
              month: month,
              firstDate: DateTime(_year),
              lastDate: DateTime(_year, DateTime.december),
              onPick: _show,
            ),
          )
        : (
            ArrowHeader(
              title: monthNames[month - 1],
              previousLabel: 'Previous month',
              nextLabel: 'Next month',
              onTitleTap: () => setState(() => _isPickingMonth = true),
              onPrevious: _step(-1),
              onNext: _step(1),
            ),
            MonthDaysGrid(
              count: DateUtils.getDaysInMonth(_year, month),
              onPick: (day) => Navigator.pop(context, yearlyDate(month, day)),
            ),
          );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space12),
            child: Column(
              children: [
                header,
                SizedBox(
                  height: MonthGrid.height,
                  child: SwipeSteps(
                    onPrevious: _step(-1),
                    onNext: _step(1),
                    child: FadeOnChange(
                      value: (month, _isPickingMonth),
                      child: grid,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: space8),
          SheetFooter(
            startLabel: 'CLOSE',
            onStart: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
