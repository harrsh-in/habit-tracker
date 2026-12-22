import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';

// The live log of one habit: every entry it has, read through its schedule.
final habitLogProvider = StreamProvider.family<HabitLog, ActionItem>((
  ref,
  item,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.entries)..where((e) => e.actionId.equals(item.id)))
      .watch()
      .map((rows) => HabitLog(item, rows, today()));
});
