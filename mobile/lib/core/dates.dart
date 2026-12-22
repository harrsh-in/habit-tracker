import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart' show DateUtils, TimeOfDay;

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

// First three letters: "Mon", "Dec".
String abbreviate(String name) => name.substring(0, 3);

// The whole app works with days from [calendarStart] to [calendarEnd]: the Home
// strip and every date picker (user choice). The range rolls with the year: 24
// years back and 24 ahead of the current year (2002 to 2050 in 2026). It is
// fixed when the app starts.
const _yearsBack = 24;
const _yearsAhead = 24;
final calendarStart = DateTime(today().year - _yearsBack);
final calendarEnd = DateTime(today().year + _yearsAhead, 12, 31);

// Reads `clock`, not `DateTime.now()`, so tests can move time past midnight.
// Screens that stay open watch `todayProvider` instead.
DateTime today() => DateUtils.dateOnly(clock.now());

DateTime clampToCalendar(DateTime d) => d.isBefore(calendarStart)
    ? calendarStart
    : d.isAfter(calendarEnd)
    ? calendarEnd
    : d;

bool inRange(DateTime d, DateTime first, DateTime last) =>
    !d.isBefore(first) && !d.isAfter(last);

// Whole days from [calendarStart]. UTC, so daylight saving never shifts the
// count.
int dayIndex(DateTime d) => DateTime.utc(
  d.year,
  d.month,
  d.day,
).difference(DateTime.utc(calendarStart.year)).inDays;

final dayCount = dayIndex(calendarEnd) + 1;

// UTC for the same reason: a plain date, no time zone lookup per cell.
DateTime dayAt(int index) => DateTime.utc(calendarStart.year, 1, 1 + index);

// "2026-12-22": how dates are stored in the database.
String isoDate(DateTime d) => d.toIso8601String().substring(0, 10);

// "09:05": how a time of day is stored in the database.
String timeToDb(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay timeFromDb(String t) => TimeOfDay(
  hour: int.parse(t.substring(0, 2)),
  minute: int.parse(t.substring(3)),
);

// "Today" when [d] is [now], else "Dec 24, 2026".
String dateTitle(DateTime d, DateTime now) => d == now
    ? 'Today'
    : '${abbreviate(monthNames[d.month - 1])} ${d.day}, ${d.year}';
