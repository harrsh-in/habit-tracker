import 'dart:convert';

import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/number_format.dart';

// Month date meaning "last day of the month".
const lastDay = -1;

// "15", or "Last" for [lastDay].
String monthDateLabel(int date) => date == lastDay ? 'Last' : '$date';

// How a yearly date is stored: June 15 is 615.
int yearlyDate(int month, int day) => month * 100 + day;

enum RepeatType {
  daily('Every day'),
  weekdays('Specific days of the week'),
  monthDates('Specific dates of the month'),
  yearly('Specific dates of the year'),
  times('Some days per period');

  const RepeatType(this.label);

  final String label;
}

enum Period {
  week('Week', 7),
  month('Month', 31),
  year('Year', 365);

  const Period(this.label, this.max);

  final String label;
  final int max;

  // The label inside a sentence: "3 days per week".
  String get unit => label.toLowerCase();

  // First day of the period that holds [date]. Weeks start on Monday.
  DateTime startOf(DateTime date) => switch (this) {
    week => DateUtils.addDaysToDate(date, 1 - date.weekday),
    month => DateTime(date.year, date.month),
    year => DateTime(date.year),
  };

  // First day of the period after the one that starts on [start].
  DateTime after(DateTime start) => switch (this) {
    week => DateUtils.addDaysToDate(start, 7),
    month => DateTime(start.year, start.month + 1),
    year => DateTime(start.year + 1),
  };

  // "December 2026" or "2026". A week has no title of its own.
  String titleOf(DateTime date) => this == year
      ? '${date.year}'
      : '${monthNames[date.month - 1]} ${date.year}';
}

// `days` holds: weekdays 1 (Monday) to 7 (Sunday), month dates 1 to 31 or `lastDay`, yearly dates as [yearlyDate].
class Recurrence {
  const Recurrence({
    this.type = RepeatType.daily,
    this.days = const {},
    this.count = 1,
    this.period = Period.week,
  });

  // Reads a rule written by [toRule]. No rule means every day.
  factory Recurrence.fromRule(String? rule) {
    if (rule == null) return const Recurrence();
    final json = jsonDecode(rule) as Map<String, dynamic>;
    return Recurrence(
      type: RepeatType.values.byName(json['type'] as String),
      days: {...?(json['days'] as List<dynamic>?)?.cast<int>()},
      count: json['count'] as int? ?? 1,
      period: Period.values.byName(
        json['period'] as String? ?? Period.week.name,
      ),
    );
  }

  final RepeatType type;
  final Set<int> days;
  final int count;
  final Period period;

  // What the user must fix before this rule can be used, or null if valid.
  String? get error => switch (type) {
    RepeatType.daily => null,
    RepeatType.times =>
      count >= 1 && count <= period.max
          ? null
          : 'Enter 1 to ${period.max} days per ${period.unit}.',
    RepeatType.weekdays => days.isEmpty ? 'Pick at least one day.' : null,
    _ => days.isEmpty ? 'Pick at least one date.' : null,
  };

  // "Some days per period" counts any day, so it shows on every day. A month date missing from a short month (the 31st in April) is skipped.
  bool occursOn(DateTime date) => switch (type) {
    RepeatType.daily || RepeatType.times => true,
    RepeatType.weekdays => days.contains(date.weekday),
    RepeatType.monthDates =>
      days.contains(date.day) ||
          (days.contains(lastDay) &&
              date.day == DateUtils.getDaysInMonth(date.year, date.month)),
    RepeatType.yearly => days.contains(yearlyDate(date.month, date.day)),
  };

  List<int> get sortedDays => sortDays(days);

  // In calendar order, with [lastDay] at the end.
  static List<int> sortDays(Set<int> days) => days.toList()
    ..sort(
      (first, second) => (first == lastDay ? 1 << 20 : first).compareTo(
        second == lastDay ? 1 << 20 : second,
      ),
    );

  Recurrence copyWith({Set<int>? days, int? count, Period? period}) =>
      Recurrence(
        type: type,
        days: days ?? this.days,
        count: count ?? this.count,
        period: period ?? this.period,
      );

  String label(int day) => switch (type) {
    RepeatType.weekdays => abbreviate(weekdayNames[day - 1]),
    RepeatType.yearly => monthDay(day ~/ 100, day % 100),
    _ => monthDateLabel(day),
  };

  String get summary => switch (type) {
    RepeatType.daily => type.label,
    RepeatType.times => '${plural(count, 'day')} per ${period.unit}',
    _ => sortedDays.map(label).join(', '),
  };

  String toRule() => jsonEncode({
    'type': type.name,
    if (days.isNotEmpty) 'days': sortedDays,
    if (type == RepeatType.times) ...{'count': count, 'period': period.name},
  });
}
