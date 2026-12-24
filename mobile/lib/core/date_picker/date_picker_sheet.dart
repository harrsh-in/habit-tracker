import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/date_picker/month_header.dart';
import 'package:nudge/core/date_picker/month_of_year_grid.dart';
import 'package:nudge/core/date_picker/year_grid.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/sheet_footer.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';

// What the picker returns, and the grid that shows it.
enum DateUnit {
  day('TODAY'),
  month('THIS MONTH'),
  year('THIS YEAR');

  const DateUnit(this.nowLabel);

  // The button that picks the current one.
  final String nowLabel;
}

// The one date picker of the app: a bottom sheet with a month grid, a year grid and CLOSE / TODAY. Returns the tapped date. CLOSE returns null, TODAY returns today. Days outside [firstDate] to [lastDate] (default: the app range) are shown but cannot be picked. With a bigger [unit] the tap on a month or a year is the answer, and its first day is returned. [view] opens the sheet on a bigger grid than [unit]; the steps after it stay the same.
Future<DateTime?> showDatePickerSheet(
  BuildContext context, {
  required DateTime initial,
  DateTime? firstDate,
  DateTime? lastDate,
  DateUnit unit = DateUnit.day,
  DateUnit? view,
}) => showModalBottomSheet<DateTime>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _DatePickerSheet(
    initial: initial,
    firstDate: firstDate ?? calendarStart,
    lastDate: lastDate ?? calendarEnd,
    unit: unit,
    view: view ?? unit,
  ),
);

class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({
    required this.initial,
    required this.firstDate,
    required this.lastDate,
    required this.unit,
    required this.view,
  });

  final DateTime initial;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateUnit unit;
  final DateUnit view;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late var _month = DateTime(widget.initial.year, widget.initial.month);
  late var _view = widget.view;

  // The nearest month in range.
  DateTime _clampMonth(DateTime month) => clampDate(
    month,
    DateTime(widget.firstDate.year, widget.firstDate.month),
    DateTime(widget.lastDate.year, widget.lastDate.month),
  );

  // An arrow or a swipe, one back (-1) or forward (1): a month over the days, a year over the months. Null (disabled) at the end of the range, and over the years, which scroll.
  VoidCallback? _step(int by) {
    if (_view == DateUnit.year) return null;
    final isMonthView = _view == DateUnit.month;
    final target = _clampMonth(
      DateUtils.addMonthsToMonthDate(_month, isMonthView ? by * 12 : by),
    );
    final moved = isMonthView
        ? target.year - _month.year
        : DateUtils.monthDelta(_month, target);
    return moved.sign == by ? () => setState(() => _month = target) : null;
  }

  // Tapping the month or the year opens that picker, and tapping it again goes back to the grid of the [DateUnit] being picked.
  void _toggle(DateUnit view) =>
      setState(() => _view = _view == view ? widget.unit : view);

  // Keeps the same month in the new year (or the nearest month in range), then asks for the month.
  void _pickYear(int year) {
    if (widget.unit == DateUnit.year) {
      Navigator.pop(context, DateTime(year));
      return;
    }
    setState(() {
      _month = _clampMonth(DateTime(year, _month.month));
      _view = DateUnit.month;
    });
  }

  void _pickMonth(int month) {
    final picked = DateTime(_month.year, month);
    if (widget.unit == DateUnit.month) {
      Navigator.pop(context, picked);
      return;
    }
    setState(() {
      _month = picked;
      _view = DateUnit.day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = today();
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Scrolls on a phone held sideways, where the days do not fit. The footer stays in view.
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: space12),
                child: Column(
                  children: [
                    if (widget.unit != DateUnit.year)
                      MonthHeader(
                        month: _month,
                        arrowUnit: _view == DateUnit.day ? 'month' : 'year',
                        onPrevious: _step(-1),
                        onNext: _step(1),
                        onMonthTap: () => _toggle(DateUnit.month),
                        onYearTap: () => _toggle(DateUnit.year),
                      ),
                    SizedBox(
                      height: MonthGrid.height,
                      child: SwipeSteps(
                        onPrevious: _step(-1),
                        onNext: _step(1),
                        child: FadeOnChange(
                          value: _view,
                          child: switch (_view) {
                            DateUnit.day => MonthGrid(
                              month: _month,
                              selected: widget.initial,
                              firstDate: widget.firstDate,
                              lastDate: widget.lastDate,
                              onPick: (date) => Navigator.pop(context, date),
                            ),
                            DateUnit.month => MonthOfYearGrid(
                              year: _month.year,
                              month: _month.month,
                              firstDate: widget.firstDate,
                              lastDate: widget.lastDate,
                              onPick: _pickMonth,
                            ),
                            DateUnit.year => YearGrid(
                              year: _month.year,
                              firstYear: widget.firstDate.year,
                              lastYear: widget.lastDate.year,
                              onPick: _pickYear,
                            ),
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: space8),
          SheetFooter(
            endLabel: widget.unit.nowLabel,
            onEnd: inRange(now, widget.firstDate, widget.lastDate)
                ? () => Navigator.pop(context, now)
                : null,
          ),
        ],
      ),
    );
  }
}
