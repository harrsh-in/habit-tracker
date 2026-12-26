import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/repeat_type.dart';

void main() {
  test('fromRule reads what toRule wrote', () {
    const rule = Recurrence(
      type: RepeatType.times,
      count: 3,
      period: Period.month,
    );
    final read = Recurrence.fromRule(rule.toRule());
    expect(
      (read.type, read.count, read.period),
      (RepeatType.times, 3, Period.month),
    );
    expect(Recurrence.fromRule(null).type, RepeatType.daily);
  });

  test('a period starts and ends on whole weeks, months and years', () {
    final tuesday = DateTime(2026, 12, 22);
    expect(Period.week.startOf(tuesday), DateTime(2026, 12, 21));
    expect(Period.week.after(DateTime(2026, 12, 21)), DateTime(2026, 12, 28));
    expect(Period.month.startOf(tuesday), DateTime(2026, 12));
    expect(Period.month.after(DateTime(2026, 12)), DateTime(2027));
    expect(Period.year.startOf(tuesday), DateTime(2026));
    expect(Period.year.after(DateTime(2026)), DateTime(2027));
  });

  test('summary reads each repeat type in words', () {
    expect(const Recurrence().summary, 'Every day');
    expect(const Recurrence(type: RepeatType.times).summary, '1 day per week');
    expect(
      const Recurrence(
        type: RepeatType.times,
        count: 3,
        period: Period.month,
      ).summary,
      '3 days per month',
    );
    expect(
      const Recurrence(type: RepeatType.monthDates, days: {lastDay, 5}).summary,
      '5, Last',
    );
  });

  test('occursOn follows each repeat type', () {
    Recurrence rule(RepeatType type, Set<int> days) =>
        Recurrence.fromRule(Recurrence(type: type, days: days).toRule());

    // 2026-12-21 is a Monday.
    expect(
      rule(RepeatType.weekdays, {1}).occursOn(DateTime(2026, 12, 21)),
      true,
    );
    expect(
      rule(RepeatType.weekdays, {1}).occursOn(DateTime(2026, 12, 22)),
      false,
    );

    final lastDays = rule(RepeatType.monthDates, {lastDay, 31});
    expect(lastDays.occursOn(DateTime(2026, 2, 28)), true);
    expect(lastDays.occursOn(DateTime(2026, 2, 27)), false);
    // The 31st is skipped in a 30 day month, so only "Last" matches the 30th.
    expect(
      rule(RepeatType.monthDates, {31}).occursOn(DateTime(2026, 4, 30)),
      false,
    );

    final june15 = rule(RepeatType.yearly, {615});
    expect(june15.occursOn(DateTime(2026, 6, 15)), true);
    expect(june15.occursOn(DateTime(2026, 6, 16)), false);

    expect(
      const Recurrence(type: RepeatType.times).occursOn(DateTime(2026)),
      true,
    );
  });
}
