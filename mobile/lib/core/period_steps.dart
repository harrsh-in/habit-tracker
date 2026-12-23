import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/usage_data/log_period.dart';
import 'package:material_ui/material_ui.dart';

// The moves to the month or year before and after the one that starts on [first], for arrows and swipes. They go back as far as the Home calendar and end at the month or year of [last]. Null means there is none. [onDay] gets a day of the new one.
({VoidCallback? onPrevious, VoidCallback? onNext}) periodSteps({
  required Period period,
  required DateTime first,
  required DateTime last,
  required ValueChanged<DateTime> onDay,
}) {
  VoidCallback? stepTo(DateTime day) => inRange(day, calendarStart, last)
      ? () {
          logPeriod(period, day);
          onDay(day);
        }
      : null;
  return (
    onPrevious: stepTo(DateUtils.addDaysToDate(first, -1)),
    onNext: stepTo(period.after(first)),
  );
}
