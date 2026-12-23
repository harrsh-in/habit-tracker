import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';

// The user moved to the month or year that holds [day]. Firebase adds the screen.
void logPeriod(Period period, DateTime day) {
  final shown = period.startOf(day);
  final current = period.startOf(today());
  logEvent('month_changed', {
    'period': period.name,
    'time': shown.isBefore(current)
        ? 'past'
        : shown.isAfter(current)
        ? 'future'
        : 'current',
  });
}
