import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/today_provider.dart';

// The live log of one habit: every entry it has, read through its schedule. Dropped when no screen shows it, so its query stops.
final habitLogProvider = StreamProvider.autoDispose
    .family<HabitLog, ActionItem>((providerRef, item) {
      final database = providerRef.watch(databaseProvider);
      final now = providerRef.watch(todayProvider);
      return (database.select(database.entries)
            ..where((entry) => entry.actionId.equals(item.actionId)))
          .watch()
          .map((rows) => HabitLog(item, rows, now));
    });
