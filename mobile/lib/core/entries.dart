import 'package:drift/drift.dart';
import 'package:nudge/core/activities.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The entry of one item on one day.
Expression<bool> isEntryOf(
  $EntriesTable entry,
  String actionId,
  DateTime day,
) => entry.actionId.equals(actionId) & entry.date.equals(isoDate(day));

// The number of [day] is judged by the target of its [entry], else by the one of the item. Null for an item with no number.
extension DayTarget on ActionItem {
  double? targetOn(Entry? entry) => entry?.target ?? target;
}

// Reads the entry of [day] of the item [actionId], if it has one.
SimpleSelectStatement<$EntriesTable, Entry> entryOf(
  AppDatabase database,
  String actionId,
  DateTime day,
) =>
    database.select(database.entries)
      ..where((entry) => isEntryOf(entry, actionId, day));

// Entries by item id, in one pass.
Map<String, List<Entry>> entriesByItem(List<Entry> entries) {
  final byItem = <String, List<Entry>>{};
  for (final entry in entries) {
    byItem.putIfAbsent(entry.actionId, () => []).add(entry);
  }
  return byItem;
}

// The oldest date that can count towards a goal on [day]: the longest period is a year, and the week that holds January 1 can start in December.
String oldestCountedDate(DateTime day) => isoDate(DateTime(day.year - 1, 12));

// Marks [day] of the item [actionId]. There is one entry per item and day, so this adds it or changes it, and brings it back after a reset. Only what you pass changes: a null [status] and absent values stay as they are. The number of a numeric item goes through [saveAmount], which works out the status.
Future<void> saveEntry(
  AppDatabase database,
  String actionId,
  DateTime day, {
  ItemStatus? status,
  Value<String?> note = const Value.absent(),
  Value<double?> amount = const Value.absent(),
  Value<double?> target = const Value.absent(),
}) {
  final changes = EntriesCompanion(
    status: Value.absentIfNull(status),
    note: note,
    amount: amount,
    target: target,
    updatedAt: Value(timestamp()),
    deletedAt: const Value(null),
  );
  return database.transaction(() async {
    await database
        .into(database.entries)
        .insert(
          changes.copyWith(
            actionId: Value(actionId),
            date: Value(isoDate(day)),
          ),
          onConflict: DoUpdate((_) => changes),
        );
    await logActivity(database, actionId, day);
    if (note.present) logEvent(UsageEvent.noteChanged);
  });
}

// Saves the number of [day] for a numeric item, judged by [target]. Such an item gets its status only from this or a skip (user choice). A null [amount] clears the number and keeps the note.
Future<void> saveAmount(
  AppDatabase database,
  String actionId,
  DateTime day, {
  required double? amount,
  required double target,
}) => saveEntry(
  database,
  actionId,
  day,
  status: ItemStatus.forAmount(amount ?? 0, target),
  amount: Value(amount),
  target: Value(amount == null ? null : target),
);

// Clears the result, the number and the note of [day]. The row stays as a tombstone.
Future<void> resetEntry(AppDatabase database, String actionId, DateTime day) {
  final now = timestamp();
  return database.transaction(() async {
    await (database.update(
      database.entries,
    )..where((entry) => isEntryOf(entry, actionId, day))).write(
      EntriesCompanion(
        status: const Value(ItemStatus.pending),
        note: const Value(null),
        amount: const Value(null),
        target: const Value(null),
        updatedAt: Value(now),
        deletedAt: Value(now),
      ),
    );
    await logActivity(database, actionId, day);
  });
}
