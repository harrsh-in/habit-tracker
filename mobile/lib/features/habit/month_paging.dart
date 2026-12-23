import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/usage_data/log_period.dart';
import 'package:material_ui/material_ui.dart';

// A month shown with arrows, this month to start with, that moves only inside [calendarStart] to [calendarEnd]. For screens with a `MonthHeader`.
mixin MonthPaging<T extends StatefulWidget> on State<T> {
  var month = DateTime(today().year, today().month);

  void showMonth(DateTime next) {
    logPeriod(Period.month, next);
    setState(() => month = next);
  }

  // A tap that moves [by] months, or null (arrow disabled) when that month is outside the calendar range.
  VoidCallback? step(int by) {
    final next = DateUtils.addMonthsToMonthDate(month, by);
    return DateUtils.monthDelta(calendarStart, next) >= 0 &&
            DateUtils.monthDelta(next, calendarEnd) >= 0
        ? () => showMonth(next)
        : null;
  }
}
