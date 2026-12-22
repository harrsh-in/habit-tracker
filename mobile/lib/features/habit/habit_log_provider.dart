import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/today_provider.dart';

// The live log of one habit: every entry it has, read through its schedule.
final habitLogProvider = StreamProvider.family<HabitLog, ActionItem>((
  ref,
  item,
) {
  final db = ref.watch(databaseProvider);
  final now = ref.watch(todayProvider);
  return (db.select(db.entries)..where((e) => e.actionId.equals(item.id)))
      .watch()
      .map((rows) => HabitLog(item, rows, now));
});
