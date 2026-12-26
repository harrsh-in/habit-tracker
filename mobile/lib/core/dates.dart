import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart'
    show DateUtils, DefaultMaterialLocalizations, TimeOfDay;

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

// The whole app works with days from [calendarStart] to [calendarEnd]: the Home dates and every date picker (user choice). The range rolls with the year: 24 years back and 24 ahead of the current year (2002 to 2050 in 2026). It is fixed when the app starts.
const _yearsBack = 24;
const _yearsAhead = 24;
final calendarStart = DateTime(today().year - _yearsBack);
final calendarEnd = DateTime(today().year + _yearsAhead, 12, 31);

// Reads `clock`, not `DateTime.now()`, so tests can move time past midnight. Screens that stay open watch `todayProvider` instead.
DateTime today() => DateUtils.dateOnly(clock.now());

// This moment as the database stores it: milliseconds since 1970.
int timestamp() => clock.now().millisecondsSinceEpoch;

DateTime clampDate(DateTime date, DateTime first, DateTime last) =>
    date.isBefore(first)
    ? first
    : date.isAfter(last)
    ? last
    : date;

DateTime clampToCalendar(DateTime date) =>
    clampDate(date, calendarStart, calendarEnd);

bool inRange(DateTime date, DateTime first, DateTime last) =>
    !date.isBefore(first) && !date.isAfter(last);

// Whole days from [calendarStart]. UTC, so daylight saving never shifts the count.
int dayIndex(DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(calendarStart.year)).inDays;

// "2026-12-22": how dates are stored in the database.
String isoDate(DateTime date) => date.toIso8601String().substring(0, 10);

// "09:05": how a time of day is stored in the database.
String timeToDb(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

TimeOfDay timeFromDb(String time) => TimeOfDay(
  hour: int.parse(time.substring(0, 2)),
  minute: int.parse(time.substring(3)),
);

// "7:00 AM": the time in a notification. Always like this, as a notification button plans outside the app, where the 24-hour setting of the phone is not known.
String notificationTime(TimeOfDay time) =>
    const DefaultMaterialLocalizations().formatTimeOfDay(time);

// "Dec 24".
String monthDay(int month, int day) =>
    '${abbreviate(monthNames[month - 1])} $day';

// "Dec 24, 2026".
String fullDate(DateTime date) =>
    '${monthDay(date.month, date.day)}, ${date.year}';

// "Today" when [date] is [now], else "Dec 24, 2026".
String dateTitle(DateTime date, DateTime now) =>
    date == now ? 'Today' : fullDate(date);

// "Due Dec 22", with the year only when it is not the year of [now].
String dueOn(DateTime date, DateTime now) =>
    'Due ${date.year == now.year ? monthDay(date.month, date.day) : dateTitle(date, now)}';

// "Starts on Jan 5, 2027": an item that has not started by [now].
String startsOn(DateTime start, DateTime now) =>
    'Starts on ${dateTitle(start, now)}';
