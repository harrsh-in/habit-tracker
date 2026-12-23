import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/features/today/day_items.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// Ids of the "some days per period" items that need no more done days in the week, month or year of the selected date.
final metGoalsProvider = StreamProvider<Set<String>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final date = providerRef.watch(selectedDateProvider);
  final now = providerRef.watch(todayProvider);
  final items = [
    for (final item
        in providerRef.watch(dayItemsProvider).value ?? const <ActionItem>[])
      if (Recurrence.fromRule(item.recurrenceRule).type == RepeatType.times)
        item,
  ];
  if (items.isEmpty) return Stream.value(const {});
  return (database.select(database.entries)..where(
        (entry) =>
            entry.actionId.isIn([for (final item in items) item.actionId]) &
            entry.date.isBiggerOrEqualValue(oldestCountedDate(date)),
      ))
      .watch()
      .map(entriesByItem)
      .map(
        (entriesOf) => {
          for (final item in items)
            if (!HabitLog(
              item,
              entriesOf[item.actionId] ?? const [],
              now,
            ).isGoalOpen(date))
              item.actionId,
        },
      );
});
