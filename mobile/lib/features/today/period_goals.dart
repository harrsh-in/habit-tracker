import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/features/today/day_items.dart';
import 'package:nudge/features/today/selected_date.dart';

// How far each "some days per period" item is in the week, month or year of the selected date, by item id. [date] is that selected date, to tell old goals from new ones while the next date loads.
final periodGoalsProvider =
    StreamProvider<({DateTime date, Map<String, PeriodGoal> goals})>((
      providerRef,
    ) {
      final database = providerRef.watch(databaseProvider);
      final date = providerRef.watch(selectedDateProvider);
      final now = providerRef.watch(todayProvider);
      final items = [
        for (final item
            in providerRef.watch(dayItemsProvider).value ??
                const <ActionItem>[])
          if (Recurrence.fromRule(item.recurrenceRule).type == RepeatType.times)
            item,
      ];
      if (items.isEmpty) return Stream.value((date: date, goals: const {}));
      return (database.select(database.entries)..where(
            (entry) =>
                entry.actionId.isIn([for (final item in items) item.actionId]) &
                entry.date.isBiggerOrEqualValue(oldestCountedDate(date)),
          ))
          .watch()
          .map(entriesByItem)
          .map(
            (entriesOf) => (
              date: date,
              goals: {
                for (final item in items)
                  item.actionId: HabitLog(
                    item,
                    entriesOf[item.actionId] ?? const [],
                    now,
                  ).goalOn(date),
              },
            ),
          );
    });
