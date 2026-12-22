import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:uuid/uuid.dart';

// Marks [day] of the item [actionId]. There is one entry per item and day, so this adds it or changes it, and brings it back after a reset. Only what you pass changes: a null [status] and an absent [note] stay as they are.
Future<void> saveEntry(
  AppDatabase database,
  String actionId,
  DateTime day, {
  ItemStatus? status,
  Value<String?> note = const Value.absent(),
}) {
  final changes = EntriesCompanion(
    status: status == null ? const Value.absent() : Value(status.name),
    note: note,
    updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    deletedAt: const Value(null),
  );
  return database
      .into(database.entries)
      .insert(
        changes.copyWith(
          entryId: Value(const Uuid().v4()),
          actionId: Value(actionId),
          date: Value(isoDate(day)),
        ),
        onConflict: DoUpdate(
          (_) => changes,
          target: [database.entries.actionId, database.entries.date],
        ),
      );
}

// Clears the result and the note of [day]. The row stays as a tombstone.
Future<void> resetEntry(AppDatabase database, String actionId, DateTime day) {
  final now = DateTime.now().millisecondsSinceEpoch;
  return (database.update(database.entries)..where(
        (entry) =>
            entry.actionId.equals(actionId) & entry.date.equals(isoDate(day)),
      ))
      .write(
        EntriesCompanion(
          status: Value(ItemStatus.pending.name),
          note: const Value(null),
          updatedAt: Value(now),
          deletedAt: Value(now),
        ),
      );
}
