import 'package:flutter/foundation.dart' show mergeSort;
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';

// Open tasks first, the oldest date on top, as it waits the longest. Then the done ones, the latest date on top. Tasks of one day keep their Home order, which is why this is not `List.sort`: it can swap equal items.
List<HabitLog> sortTasks(List<HabitLog> logs) {
  bool isDone(HabitLog log) => log.statusOn(log.start) == ItemStatus.done;
  final open = logs.where((log) => !isDone(log)).toList();
  final done = logs.where(isDone).toList();
  mergeSort(open, compare: (one, other) => one.start.compareTo(other.start));
  mergeSort(done, compare: (one, other) => other.start.compareTo(one.start));
  return [...open, ...done];
}
