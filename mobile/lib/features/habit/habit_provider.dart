import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';

// One live item by [actionId]. Null once it is deleted. Dropped when no screen shows it, so its query stops.
final habitProvider = StreamProvider.autoDispose.family<ActionItem?, String>((
  providerRef,
  actionId,
) {
  final database = providerRef.watch(databaseProvider);
  return (database.select(database.actions)..where(
        (action) =>
            action.actionId.equals(actionId) & action.deletedAt.isNull(),
      ))
      .watchSingleOrNull();
});
