import 'dart:convert';

import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/repeat_type.dart';

// Month date meaning "last day of the month".
const lastDay = -1;

// "15", or "Last" for [lastDay].
String monthDateLabel(int date) => date == lastDay ? 'Last' : '$date';

// How a yearly date is stored: June 15 is 615.
int yearlyDate(int month, int day) => month * 100 + day;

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
