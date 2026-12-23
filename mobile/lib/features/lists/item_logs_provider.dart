import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/active_items.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/today_provider.dart';

// Every item of one kind, whatever its dates, in Home order, with all its entries. Read together: a card that loaded its own entries would be empty for a moment each time it scrolls back into view.
final itemLogsProvider = StreamProvider.family<List<HabitLog>, ActionKind>((
  providerRef,
  kind,
) {
  final database = providerRef.watch(databaseProvider);
  final AppDatabase(:actions, :entries) = database;
  final now = providerRef.watch(todayProvider);
  return (activeItems(database)
        ..where((action) => action.kind.equalsValue(kind)))
      .join([
        leftOuterJoin(entries, entries.actionId.equalsExp(actions.actionId)),
      ])
      .watch()
      .map((rows) {
        final entriesOf = <ActionItem, List<Entry>>{};
        for (final row in rows) {
          entriesOf.putIfAbsent(row.readTable(actions), () => []).addAll([
            ?row.readTableOrNull(entries),
          ]);
        }
        return [
          for (final MapEntry(key: item, value: marks) in entriesOf.entries)
            HabitLog(item, marks, now),
        ];
      });
});
