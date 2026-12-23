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
