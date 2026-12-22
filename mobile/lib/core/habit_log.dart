import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

// What the entries of one habit say, read through its schedule. Plain logic: no
// database and no widgets, so streak, score and counts all start here.
class HabitLog {
  HabitLog(this.item, this._entries, this.today)
    : recurrence = Recurrence.fromRule(item.recurrenceRule);

  final ActionItem item;
  final Iterable<Entry> _entries;
  final DateTime today;
  final Recurrence recurrence;
  // Date (`isoDate`) to the result marked on it: done, failed or skipped. Only
  // days the habit is on: a mark left off the schedule by an edit of the start,
  // end or repeat does not count anywhere.
  late final results = {
    for (final e in _entries)
      if (_isOn(DateTime.parse(e.date))) e.date: ?ItemStatus.resultOf(e),
  };
  // Date (`isoDate`) to the note written on it.
  late final notes = {
    for (final e in _entries)
      if (e.deletedAt == null) e.date: ?e.note,
  };

  // The notes written in [month], oldest day first.
  List<({DateTime day, String note})> notesIn(DateTime month) => [
    for (final e
        in notes.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
      if (DateUtils.isSameMonth(DateTime.parse(e.key), month))
        (day: DateTime.parse(e.key), note: e.value),
  ];

  DateTime get start => DateTime.parse(item.startDate);

  DateTime? get _end =>
      item.endDate == null ? null : DateTime.parse(item.endDate!);

  // The last day that counts: today, or the end date when it is earlier.
  DateTime get last {
    final end = _end;
    return end != null && end.isBefore(today) ? end : today;
  }

  // "Some days per period" is judged per week, month or year, not per day.
  bool get _byPeriod => recurrence.type == RepeatType.times;

  // Every day from [start] to [last].
  Iterable<DateTime> get days sync* {
    for (var d = start; !d.isAfter(last); d = DateUtils.addDaysToDate(d, 1)) {
      yield d;
    }
  }

  // False before the start, after the end and on days off the schedule.
  bool _isOn(DateTime day) {
    final end = _end;
    return !day.isBefore(start) &&
        (end == null || !day.isAfter(end)) &&
        recurrence.occursOn(day);
  }

  // How [day] shows, or null when the habit is not on that day. A past day
  // with no mark shows pending, as it can still be marked late. "Some days per
  // period" has no fixed days, so only today can be pending, and only while
  // the quota is not met; its past days with no mark show plain.
  ItemStatus? statusOn(DateTime day) {
    if (!_isOn(day)) return null;
    final result = results[isoDate(day)];
    if (result != null) return result;
    if (day.isAfter(today)) return ItemStatus.upcoming;
    return !_byPeriod ||
            (day == today && doneIn(recurrence.period, day) < recurrence.count)
        ? ItemStatus.pending
        : null;
  }

  // Done days from [from] up to, not including, [before].
  int doneBetween(DateTime from, DateTime before) {
    final (a, b) = (isoDate(from), isoDate(before));
    return results.entries
        .where(
          (e) =>
              e.value == ItemStatus.done &&
              e.key.compareTo(a) >= 0 &&
              e.key.compareTo(b) < 0,
        )
        .length;
  }

  // Done days in each period of the schedule, by the first day of the period.
  // Counted in one pass, so [steps] does not scan every mark per period.
  late final _donePerPeriod = results.entries
      .where((e) => e.value == ItemStatus.done)
      .fold(
        <DateTime, int>{},
        (counts, e) => counts
          ..update(
            recurrence.period.startOf(DateTime.parse(e.key)),
            (n) => n + 1,
            ifAbsent: () => 1,
          ),
      );

  // One step per scheduled day, or per period for "some days per period", in
  // order. A step is done, failed, skipped or pending (still open: today, or
  // the running period). A past day with no mark is failed (missed) for the
  // streak and the score, even though [statusOn] shows it pending (user
  // choice). Worked out once, as streak and score both read it.
  late final List<ItemStatus> steps = _byPeriod
      ? [
          for (
            var s = recurrence.period.startOf(start);
            !s.isAfter(last);
            s = recurrence.period.after(s)
          )
            if ((_donePerPeriod[s] ?? 0) >= recurrence.count)
              ItemStatus.done
            else if (recurrence.period.after(s).isAfter(today))
              ItemStatus.pending
            else
              ItemStatus.failed,
        ]
      : [
          for (final d in days)
            if (recurrence.occursOn(d))
              results[isoDate(d)] ??
                  (d == today ? ItemStatus.pending : ItemStatus.failed),
        ];

  // Done days in the [period] that holds [day].
  int doneIn(Period period, DateTime day) {
    final s = period.startOf(day);
    return doneBetween(s, period.after(s));
  }
}
