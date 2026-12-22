import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// The entries of the selected date, by item id.
final dayEntriesProvider = StreamProvider<Map<String, Entry>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final selectedIsoDate = isoDate(providerRef.watch(selectedDateProvider));
  return (database.select(database.entries)
        ..where((entry) => entry.date.equals(selectedIsoDate)))
      .watch()
      .map((rows) => {for (final entry in rows) entry.actionId: entry});
});
