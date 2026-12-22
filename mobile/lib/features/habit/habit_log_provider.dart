import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/today_provider.dart';

// The live log of one habit: every entry it has, read through its schedule. Dropped when no screen shows it, so its query stops.
final habitLogProvider = StreamProvider.autoDispose
    .family<HabitLog, ActionItem>((ref, item) {
      final db = ref.watch(databaseProvider);
      final now = ref.watch(todayProvider);
      return (db.select(db.entries)
            ..where((entry) => entry.actionId.equals(item.id)))
          .watch()
          .map((rows) => HabitLog(item, rows, now));
    });
