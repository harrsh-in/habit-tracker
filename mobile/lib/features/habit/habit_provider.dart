import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';

// One live item by id. Null once it is deleted. Dropped when no screen shows it, so its query stops.
final habitProvider = StreamProvider.autoDispose.family<ActionItem?, String>((
  ref,
  id,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.actions)
        ..where((action) => action.id.equals(id) & action.deletedAt.isNull()))
      .watchSingleOrNull();
});
