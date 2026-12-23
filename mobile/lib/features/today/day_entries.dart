import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/features/today/selected_date.dart';

// The entries of the selected date, by item id.
final dayEntriesProvider = StreamProvider<Map<String, Entry>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final selectedIsoDate = isoDate(providerRef.watch(selectedDateProvider));
  return (database.select(database.entries)
        ..where((entry) => entry.date.equals(selectedIsoDate)))
      .watch()
      .map((rows) => {for (final entry in rows) entry.actionId: entry});
});
