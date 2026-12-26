import 'dart:math';

import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/repeat_type.dart';

typedef HabitStep = ({DateTime day, ItemStatus status});
typedef PeriodGoal = ({int done, int target, Period period});

// What the entries of one habit say, read through its schedule. Plain logic: no database and no widgets, so streak, score and counts all start here.
class HabitLog {
  HabitLog(this.item, this._entries, this.today)
    : recurrence = Recurrence.fromRule(item.recurrenceRule);

  final ActionItem item;
  final Iterable<Entry> _entries;
  final DateTime today;
  final Recurrence recurrence;

  // Date (`isoDate`) to the result marked on it: done, failed or skipped. Only days the habit is on: a mark left off the schedule by an edit of the start, end or repeat does not count anywhere.
  late final results = {
    for (final entry in _entries)
      if (isOn(DateTime.parse(entry.date)))
        entry.date: ?ItemStatus.resultOf(entry, today),
  };

  // Date (`isoDate`) to the number entered on it, for a numeric item. A number below the target counts too.
  late final amounts = {
    for (final entry in _entries)
      if (isOn(DateTime.parse(entry.date))) entry.date: ?entry.amount,
  };

  Entry? entryOn(DateTime day) {
    final date = isoDate(day);
    return _entries.where((entry) => entry.date == date).firstOrNull;
  }

  // Date (`isoDate`) to the note written on it.
  late final notes = {
    for (final entry in _entries)
      if (entry.deletedAt == null) entry.date: ?entry.note,
  };

  // The notes written in [month], oldest day first.
  List<({DateTime day, String note})> notesIn(DateTime month) => [
    for (final dayNote
        in notes.entries.toList()
          ..sort((first, second) => first.key.compareTo(second.key)))
      if (DateUtils.isSameMonth(DateTime.parse(dayNote.key), month))
        (day: DateTime.parse(dayNote.key), note: dayNote.value),
  ];

  // Kept, as [isOn] reads both dates for every day and every mark.
  late final DateTime start = item.start;

  late final DateTime? _end = item.end;

  // The last day that counts: today, or the end date when it is earlier.
  DateTime get last {
    final end = _end;
    return end != null && end.isBefore(today) ? end : today;
  }

  // "Some days per period" is judged per week, month or year, not per day.
  bool get isByPeriod => recurrence.type == RepeatType.times;

  // Every day from [start] to [last].
  Iterable<DateTime> get days sync* {
    for (
      var day = start;
      !day.isAfter(last);
      day = DateUtils.addDaysToDate(day, 1)
    ) {
      yield day;
    }
  }

  // False before the start, after the end and on days off the schedule.
  bool isOn(DateTime day) {
    final end = _end;
    return !day.isBefore(start) &&
        (end == null || !day.isAfter(end)) &&
        recurrence.occursOn(day);
  }

  // Whether a tap on [day] can change its status: a day the habit is on, up to today.
  bool canMark(DateTime day) => isOn(day) && !day.isAfter(today);

  // How [day] shows, or null when the habit is not on that day. A past day with no mark shows pending, as it can still be marked late. "Some days per period" has no fixed days, so only today can be pending, and only while the quota is not met; its past days with no mark show plain.
  ItemStatus? statusOn(DateTime day) {
    if (!isOn(day)) return null;
    final result = results[isoDate(day)];
    if (result != null) return result;
    if (day.isAfter(today)) return ItemStatus.upcoming;
    return !isByPeriod || (day == today && isGoalOpen(day))
        ? ItemStatus.pending
        : null;
  }

  // Done days from [from] up to, not including, [before].
  int doneBetween(DateTime from, DateTime before) => _between(
    results,
    from,
    before,
  ).where((status) => status == ItemStatus.done).length;

  // The sum of the numbers from [from] up to, not including, [before].
  double amountBetween(DateTime from, DateTime before) =>
      _between(amounts, from, before).fold(0, (sum, amount) => sum + amount);

  Iterable<T> _between<T>(
    Map<String, T> byDate,
    DateTime from,
    DateTime before,
  ) {
    final (fromDate, beforeDate) = (isoDate(from), isoDate(before));
    return byDate.entries
        .where(
          (dated) =>
              dated.key.compareTo(fromDate) >= 0 &&
              dated.key.compareTo(beforeDate) < 0,
        )
        .map((dated) => dated.value);
  }

  // Done days in each period of the schedule, by the first day of the period. Counted in one pass, so [steps] does not scan every mark per period.
  late final _donePerPeriod = results.entries
      .where((result) => result.value == ItemStatus.done)
      .fold(
        <DateTime, int>{},
        (counts, result) => counts
          ..update(
            recurrence.period.startOf(DateTime.parse(result.key)),
            (count) => count + 1,
            ifAbsent: () => 1,
          ),
      );

  // One step per scheduled day, or per period for "some days per period", in order. A step is done, failed, skipped or pending (still open: today, or the running period). A past day with no mark is failed (missed) for the streak and the score, even though [statusOn] shows it pending (user choice). Its day is the scheduled day, or the first day of the period (the start of the habit when that is later). Worked out once, as streak and score both read it.
  late final List<HabitStep> steps = isByPeriod
      ? [
          for (
            var periodStart = recurrence.period.startOf(start);
            !periodStart.isAfter(last);
            periodStart = recurrence.period.after(periodStart)
          )
            (
              day: periodStart.isBefore(start) ? start : periodStart,
              status:
                  (_donePerPeriod[periodStart] ?? 0) >= _goalFrom(periodStart)
                  ? ItemStatus.done
                  : recurrence.period.after(periodStart).isAfter(today)
                  ? ItemStatus.pending
                  : ItemStatus.failed,
            ),
        ]
      : [
          for (final day in days)
            if (recurrence.occursOn(day))
              (
                day: day,
                status:
                    results[isoDate(day)] ??
                    (day == today ? ItemStatus.pending : ItemStatus.failed),
              ),
        ];

  // Done days the period that starts on [periodStart] needs. Never more than the days the habit is on in it: a first or last week can be cut short, and not every month has 31 days.
  int _goalFrom(DateTime periodStart) {
    final next = recurrence.period.after(periodStart);
    final end = _end;
    final first = periodStart.isBefore(start) ? start : periodStart;
    final last = end != null && end.isBefore(next)
        ? end
        : DateUtils.addDaysToDate(next, -1);
    return min(recurrence.count, dayIndex(last) - dayIndex(first) + 1);
  }

  // The done days of the period that holds [day], and how many it needs.
  PeriodGoal goalOn(DateTime day) => (
    done: doneIn(recurrence.period, day),
    target: _goalFrom(recurrence.period.startOf(day)),
    period: recurrence.period,
  );

  // Whether the period that holds [day] still needs done days.
  bool isGoalOpen(DateTime day) {
    final (:done, :target, period: _) = goalOn(day);
    return done < target;
  }

  // Done days in the [period] that holds [day].
  int doneIn(Period period, DateTime day) {
    final periodStart = period.startOf(day);
    return doneBetween(periodStart, period.after(periodStart));
  }
}
