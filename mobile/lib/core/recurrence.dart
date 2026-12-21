import 'dart:convert';

enum RepeatType {
  daily('Every day'),
  weekdays('Specific weekdays'),
  monthDates('Specific month dates'),
  yearly('Every year on start date'),
  times('Times per period');

  const RepeatType(this.label);

  final String label;
}

enum Period {
  week(7),
  month(31),
  year(365);

  const Period(this.max);

  final int max;
}

class Recurrence {
  const Recurrence({
    this.type = RepeatType.daily,
    this.days = const {},
    this.count = 1,
    this.period = Period.week,
  });

  final RepeatType type;
  final Set<int> days;
  final int count;
  final Period period;

  bool get isValid =>
      (type != RepeatType.weekdays && type != RepeatType.monthDates) ||
      days.isNotEmpty;

  Recurrence copyWith({
    RepeatType? type,
    Set<int>? days,
    int? count,
    Period? period,
  }) => Recurrence(
    type: type ?? this.type,
    days: days ?? this.days,
    count: count ?? this.count,
    period: period ?? this.period,
  );

  String toRule() => jsonEncode({
    'type': type.name,
    if (days.isNotEmpty) 'days': days.toList()..sort(),
    if (type == RepeatType.times) ...{'count': count, 'period': period.name},
  });
}
