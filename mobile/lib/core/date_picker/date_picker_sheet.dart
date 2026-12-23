import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/date_picker/month_header.dart';
import 'package:habit_tracker/core/date_picker/month_of_year_grid.dart';
import 'package:habit_tracker/core/date_picker/year_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/sheet_footer.dart';
import 'package:material_ui/material_ui.dart';

// The one date picker of the app: a bottom sheet with a month grid, a year grid and CLOSE / TODAY. Returns the tapped date. CLOSE returns null, TODAY returns today. Days outside [firstDate] to [lastDate] (default: the app range) are shown but cannot be picked.
Future<DateTime?> showDatePickerSheet(
  BuildContext context, {
  required DateTime initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) => showModalBottomSheet<DateTime>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _DatePickerSheet(
    initial: initial,
    firstDate: firstDate ?? calendarStart,
    lastDate: lastDate ?? calendarEnd,
  ),
);

class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({
    required this.initial,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initial;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

enum _View { days, months, years }

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late var _month = DateTime(widget.initial.year, widget.initial.month);
  var _view = _View.days;

  void _move(int by) =>
      setState(() => _month = DateUtils.addMonthsToMonthDate(_month, by));

  // Tapping the month or the year opens that picker, and tapping it again goes back to the days.
  void _toggle(_View view) =>
      setState(() => _view = _view == view ? _View.days : view);

  // Keeps the same month in the new year (or the nearest month in range), then asks for the month.
  void _pickYear(int year) => setState(() {
    final first = DateTime(widget.firstDate.year, widget.firstDate.month);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month);
    final month = DateTime(year, _month.month);
    _month = month.isBefore(first)
        ? first
        : month.isAfter(last)
        ? last
        : month;
    _view = _View.months;
  });

  void _pickMonth(int month) => setState(() {
    _month = DateTime(_month.year, month);
    _view = _View.days;
  });

  @override
  Widget build(BuildContext context) {
    final now = today();
    final isDaysView = _view == _View.days;
    final canPrevious =
        isDaysView && DateUtils.monthDelta(widget.firstDate, _month) > 0;
    final canNext =
        isDaysView && DateUtils.monthDelta(_month, widget.lastDate) > 0;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space12),
            child: Column(
              children: [
                MonthHeader(
                  month: _month,
                  onPrevious: canPrevious ? () => _move(-1) : null,
                  onNext: canNext ? () => _move(1) : null,
                  onMonthTap: () => _toggle(_View.months),
                  onYearTap: () => _toggle(_View.years),
                ),
                SizedBox(
                  height: MonthGrid.height,
                  child: FadeOnChange(
                    value: _view,
                    child: switch (_view) {
                      _View.days => MonthGrid(
                        month: _month,
                        selected: widget.initial,
                        firstDate: widget.firstDate,
                        lastDate: widget.lastDate,
                        onPick: (date) => Navigator.pop(context, date),
                      ),
                      _View.months => MonthOfYearGrid(
                        year: _month.year,
                        month: _month.month,
                        firstDate: widget.firstDate,
                        lastDate: widget.lastDate,
                        onPick: _pickMonth,
                      ),
                      _View.years => YearGrid(
                        year: _month.year,
                        firstYear: widget.firstDate.year,
                        lastYear: widget.lastDate.year,
                        onPick: _pickYear,
                      ),
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: space8),
          SheetFooter(
            startLabel: 'CLOSE',
            onStart: () => Navigator.pop(context),
            endLabel: 'TODAY',
            onEnd: inRange(now, widget.firstDate, widget.lastDate)
                ? () => Navigator.pop(context, now)
                : null,
          ),
        ],
      ),
    );
  }
}
