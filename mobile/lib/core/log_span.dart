import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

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

  // True when a past day has no mark or is in progress. It shows as open but counts as failed. "Some days per period" is judged per period, so a single day is never missed.
  bool get hasMissedDay =>
      !log.isByPeriod &&
      days.any(
        (day) =>
            day != log.today &&
            const {
              ItemStatus.pending,
              ItemStatus.inProgress,
            }.contains(log.statusOn(day)),
      );

  // The sum of the numbers of a numeric item.
  double get total => log.amountBetween(first, next);

  // Over every scheduled day up to today, so an empty day pulls it down (user choice). Null with no scheduled day.
  double? get dailyAverage {
    final scheduled = days.where(log.isOn).length;
    return scheduled == 0 ? null : total / scheduled;
  }

  // The month or year before this one.
  LogSpan get previous =>
      LogSpan(log, period, DateUtils.addDaysToDate(first, -1));

  String get title => period.titleOf(first);
}
