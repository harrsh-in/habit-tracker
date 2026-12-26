import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/day/watch_day_items.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/features/today/selected_date.dart';

final dayItemsProvider = StreamProvider<List<ActionItem>>(
  (providerRef) => watchDayItems(
    providerRef.watch(databaseProvider),
    date: providerRef.watch(selectedDateProvider),
    today: providerRef.watch(todayProvider),
  ),
);

// The item [actionId] as the list of the day has it now. Null when the list does not have it.
final dayItemProvider = Provider.autoDispose.family<ActionItem?, String>(
  (providerRef, actionId) => providerRef
      .watch(dayItemsProvider)
      .value
      ?.where((dayItem) => dayItem.actionId == actionId)
      .firstOrNull,
);
