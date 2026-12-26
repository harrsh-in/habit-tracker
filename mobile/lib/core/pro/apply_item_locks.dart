import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/pro/kept_items.dart';

// Locks what the plan of this moment does not cover, opens the rest, and returns the locked items. It reads the saved plan, so it also works outside the app.
Future<Set<String>> applyItemLocks(AppDatabase database) async {
  final wanted = await readPro() == null
      ? await itemsOverFreeLimit(database)
      : <String>{};
  final saved = await (database.select(
    database.itemLocks,
  )..where((lock) => lock.isLocked)).get();
  if (!setEquals({for (final lock in saved) lock.actionId}, wanted)) {
    // Starts with a write, so it waits for one from a notification button.
    await database.batch(
      (batch) => batch
        ..deleteWhere(database.itemLocks, (lock) => lock.isLocked)
        ..insertAll(database.itemLocks, [
          for (final actionId in wanted)
            ItemLocksCompanion.insert(actionId: actionId, isLocked: true),
        ], mode: InsertMode.insertOrReplace),
    );
  }
  return wanted;
}

// Whether a Free user has no room for one more item. A finished single task takes none (user choice).
Future<bool> isAtFreeLimit(AppDatabase database) async {
  final items = await _liveItems(database);
  if (items.length < freeItemLimit) return false;
  final done =
      await (database.select(database.entries)..where(
            (entry) =>
                entry.deletedAt.isNull() &
                entry.status.equalsValue(ItemStatus.done) &
                entry.actionId.isIn(_taskIds(items)),
          ))
          .get();
  return items.length - finishedTasks(items, done).length >= freeItemLimit;
}

Future<List<ActionItem>> _liveItems(AppDatabase database) => (database.select(
  database.actions,
)..where((action) => action.deletedAt.isNull())).get();

Iterable<String> _taskIds(List<ActionItem> items) => [
  for (final item in items)
    if (item.kind == ActionKind.oneOff) item.actionId,
];

// The items that are locked for a Free user, whatever the plan is now.
Future<Set<String>> itemsOverFreeLimit(AppDatabase database) async {
  final items = await _liveItems(database);
  if (items.length <= freeItemLimit) return {};
  final now = today();
  // Only what can matter, as this also runs after each change of the data.
  final entries =
      await (database.select(database.entries)..where(
            (entry) =>
                entry.deletedAt.isNull() &
                (entry.date.isBiggerOrEqualValue(firstActiveDate(now)) |
                    (entry.status.equalsValue(ItemStatus.done) &
                        entry.actionId.isIn(_taskIds(items)))),
          ))
          .get();
  final activities = database.activities;
  final lastMark = activities.changedAt.max();
  final marks =
      await (database.selectOnly(activities)
            ..addColumns([activities.actionId, lastMark])
            ..groupBy([activities.actionId]))
          .get();
  final locks = await database.select(database.itemLocks).get();
  return itemsOverLimit(
    items,
    entries: entries,
    lastMarks: {
      for (final row in marks)
        if ((row.read(activities.actionId), row.read(lastMark)) case (
          final actionId?,
          final time?,
        ))
          actionId: time,
    },
    chosen: {
      for (final lock in locks)
        if (!lock.isLocked) lock.actionId,
    },
    locked: {
      for (final lock in locks)
        if (lock.isLocked) lock.actionId,
    },
    today: now,
  );
}
