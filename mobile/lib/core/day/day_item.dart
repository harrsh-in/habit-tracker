import 'package:flutter/foundation.dart' show mergeSort;
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';

// An item in the list of [date], with how it stands on [today].
class DayItem {
  DayItem(
    this.item, {
    required DateTime date,
    required this._today,
    this.entry,
    this.goal,
  }) : day = item.kind == ActionKind.oneOff
           ? DateTime.parse(item.startDate)
           : date,
       _date = date;

  final ActionItem item;
  // The entry of [day].
  final Entry? entry;
  // Only for "some days per period".
  final PeriodGoal? goal;
  // The day the row is about. A late task keeps its own day.
  final DateTime day;
  final DateTime _date;
  final DateTime _today;

  // A task that shows on a later day than its own.
  bool get isLate => day != _date;

  late final ItemStatus status =
      ItemStatus.resultOf(entry, _today) ?? ItemStatus.forDate(day, _today);

  bool get _isGoalMet => switch (goal) {
    (:final done, :final target, period: _) => done >= target,
    null => false,
  };

  // Whether it counts in "3 of 6 done". With its goal met, an item not done on this day is not waiting for anything.
  bool get isCounted => status == ItemStatus.done || !_isGoalMet;

  // Whether it needs nothing more on this day.
  bool get isFinished =>
      _isGoalMet ||
      !const [ItemStatus.pending, ItemStatus.upcoming].contains(status);
}

// Late tasks first, the oldest on top, then what is open, then what is finished (user choice). Items of one group keep their Home order, which is why this is not `List.sort`: it can swap equal items.
List<DayItem> sortDay(List<DayItem> items) {
  final open = items.where((dayItem) => !dayItem.isFinished);
  final late = open.where((dayItem) => dayItem.isLate).toList();
  mergeSort(late, compare: (one, other) => one.day.compareTo(other.day));
  return [
    ...late,
    ...open.where((dayItem) => !dayItem.isLate),
    ...items.where((dayItem) => dayItem.isFinished),
  ];
}
