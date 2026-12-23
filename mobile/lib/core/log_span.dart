import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';

// The part of [log] inside one month or year: the [period] that holds the given day. Every card of the Statistics tab reads the same span.
class LogSpan {
  LogSpan(this.log, this.period, DateTime day) : first = period.startOf(day);

  final HabitLog log;
  final Period period;
  final DateTime first;

  // First day after the span.
  DateTime get next => period.after(first);

  bool _holds(DateTime day) => !day.isBefore(first) && day.isBefore(next);

  // The days that count, up to today.
  Iterable<DateTime> get days => log.days.where(_holds);

  // A step belongs to the span its day is in. Empty when one step is longer than the span: a goal per year says nothing about a single month.
  late final List<HabitStep> steps =
      log.isByPeriod && log.recurrence.period.index > period.index
      ? const []
      : log.steps.where((step) => _holds(step.day)).toList();

  // True when a past day has no mark. It shows pending but counts as failed.
  bool get hasMissedDay => days.any(
    (day) => day != log.today && log.statusOn(day) == ItemStatus.pending,
  );

  // "December 2026" or "2026".
  String get title => period == Period.year
      ? '${first.year}'
      : '${monthNames[first.month - 1]} ${first.year}';
}
