import 'package:nudge/core/dates.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/relative_time.dart';

// The user chose [day] on Today. [source] is where, such as the strip.
void logDay(DateTime day, {required String source}) => logEvent(
  UsageEvent.daySelected,
  {'time': relativeTime(day, today()), 'source': source},
);
