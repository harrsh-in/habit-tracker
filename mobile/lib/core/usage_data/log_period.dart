import 'package:nudge/core/dates.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/relative_time.dart';

// The user moved to the month or year that holds [day]. PostHog adds the screen.
void logPeriod(Period period, DateTime day) =>
    logEvent(UsageEvent.monthChanged, {
      'period': period.name,
      'time': relativeTime(period.startOf(day), period.startOf(today())),
    });
