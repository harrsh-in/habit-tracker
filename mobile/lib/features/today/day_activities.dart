import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/activities.dart';
import 'package:habit_tracker/core/database.dart';

// The changes of one item on one day, the latest first. Dropped when the sheet closes, so its query stops.
final dayActivitiesProvider = StreamProvider.autoDispose
    .family<List<Activity>, ({String actionId, DateTime day})>(
      (providerRef, entry) => activitiesOf(
        providerRef.watch(databaseProvider),
        entry.actionId,
        entry.day,
      ).watch(),
    );
