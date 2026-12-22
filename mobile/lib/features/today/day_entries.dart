import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// The entries of the selected date, by item id.
final dayEntriesProvider = StreamProvider<Map<String, Entry>>((ref) {
  final db = ref.watch(databaseProvider);
  final iso = isoDate(ref.watch(selectedDateProvider));
  return (db.select(db.entries)..where((e) => e.date.equals(iso))).watch().map(
    (rows) => {for (final e in rows) e.actionId: e},
  );
});
