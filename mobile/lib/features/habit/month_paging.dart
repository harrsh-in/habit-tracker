import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/usage_data/log_period.dart';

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
