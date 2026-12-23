import 'package:flutter/foundation.dart' show mergeSort;
import 'package:nudge/core/database.dart';

// Late tasks first, the oldest on top, then what is open, then what needs nothing more (user choice). Items of one group keep their Home order, which is why this is not `List.sort`: it can swap equal items.
List<ActionItem> sortDay(
  List<ActionItem> items, {
  required bool Function(ActionItem item) isLate,
  required bool Function(ActionItem item) isFinished,
}) {
  final open = items.where((item) => !isFinished(item)).toList();
  final late = open.where(isLate).toList();
  mergeSort(
    late,
    compare: (one, other) => one.startDate.compareTo(other.startDate),
  );
  return [
    ...late,
    ...open.where((item) => !isLate(item)),
    ...items.where(isFinished),
  ];
}
