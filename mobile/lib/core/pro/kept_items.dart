import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';

// The first of the last [activeDays] days up to [today], as the database stores it.
String firstActiveDate(DateTime today) =>
    isoDate(DateUtils.addDaysToDate(today, 1 - activeDays));

// The single tasks of [items] that are Done on their date. [entries] are the live ones, at least the done ones of single tasks.
Set<String> finishedTasks(List<ActionItem> items, List<Entry> entries) {
  final taskDates = {
    for (final item in items)
      if (item.kind == ActionKind.oneOff) item.actionId: item.startDate,
  };
  return {
    for (final Entry(:actionId, :date, :status) in entries)
      if (status == ItemStatus.done && taskDates[actionId] == date) actionId,
  };
}

// The items a Free user cannot open: all of [items] after the first [freeItemLimit] in this order. The chosen ones come first, then the ones that are open already (all of them before the first locks), then the ones that are not finished, then the most active: the most days with a result in the last [activeDays] days, then the latest mark, then the higher priority. A finished single task never takes the place of a new item, so choosing it counts for nothing, and among finished ones the latest done stay (user choice).
//
// [entries] are the live ones, at least those of the last [activeDays] days and the done ones of single tasks. [lastMarks] is when each item was marked last.
Set<String> itemsOverLimit(
  List<ActionItem> items, {
  required List<Entry> entries,
  required Map<String, int> lastMarks,
  required Set<String> chosen,
  required Set<String> locked,
  required DateTime today,
}) {
  final since = firstActiveDate(today);
  final until = isoDate(today);
  final finished = finishedTasks(items, entries);
  final resultDays = <String, int>{};
  for (final Entry(:actionId, :date, :status, :amount) in entries) {
    final hasResult = status != ItemStatus.pending || amount != null;
    if (hasResult && date.compareTo(since) >= 0 && date.compareTo(until) <= 0) {
      resultDays[actionId] = (resultDays[actionId] ?? 0) + 1;
    }
  }
  // The higher the earlier, compared from the first number on.
  List<int> rankOf(ActionItem item) {
    final ActionItem(:actionId, :priority) = item;
    final isFinished = finished.contains(actionId);
    return [
      if (!isFinished && chosen.contains(actionId)) 1 else 0,
      if (locked.contains(actionId)) 0 else 1,
      if (isFinished) 0 else 1,
      if (isFinished) 0 else resultDays[actionId] ?? 0,
      lastMarks[actionId] ?? 0,
      -priority,
    ];
  }

  final ranks = {for (final item in items) item.actionId: rankOf(item)};
  final ordered = ranks.entries.toList()
    ..sort((first, second) {
      for (final (index, value) in second.value.indexed) {
        final order = value.compareTo(first.value[index]);
        if (order != 0) return order;
      }
      return first.key.compareTo(second.key);
    });
  return {for (final entry in ordered.skip(freeItemLimit)) entry.key};
}
