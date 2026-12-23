import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/dates.dart';

void main() {
  test('a due date has its year only when it is another one', () {
    final now = DateTime(2026, 12, 22);
    expect(dueOn(DateTime(2026, 12, 5), now), 'Due Dec 5');
    expect(dueOn(DateTime(2025, 12, 5), now), 'Due Dec 5, 2025');
  });

  test('range rolls with the year: 24 years back, 24 ahead', () {
    final year = today().year;
    expect(calendarStart, DateTime(year - 24));
    expect(calendarEnd, DateTime(year + 24, 12, 31));
    expect(dayIndex(calendarStart), 0);
    expect(inRange(today(), calendarStart, calendarEnd), isTrue);
  });

  test('clampToCalendar keeps dates inside the range', () {
    expect(clampToCalendar(DateTime(1999)), calendarStart);
    expect(clampToCalendar(DateTime(3000)), calendarEnd);
    expect(clampToCalendar(today()), today());
  });

  test('inRange includes both ends', () {
    final first = DateTime(2030, 6, 10);
    final last = DateTime(2030, 6, 20);
    expect(inRange(first, first, last), isTrue);
    expect(inRange(last, first, last), isTrue);
    expect(inRange(DateTime(2030, 6, 9), first, last), isFalse);
    expect(inRange(DateTime(2030, 6, 21), first, last), isFalse);
  });

  test('titles and short names', () {
    final now = DateTime(2026, 12, 22);
    expect(dateTitle(now, now), 'Today');
    expect(dateTitle(DateTime(2026, 12, 24), now), 'Dec 24, 2026');
    expect(abbreviate('Wednesday'), 'Wed');
  });
}
