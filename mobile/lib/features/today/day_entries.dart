import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/day/watch_day_entries.dart';
import 'package:nudge/features/today/selected_date.dart';

final dayEntriesProvider = StreamProvider<Map<String, Entry>>(
  (providerRef) => watchDayEntries(
    providerRef.watch(databaseProvider),
    providerRef.watch(selectedDateProvider),
  ),
);
