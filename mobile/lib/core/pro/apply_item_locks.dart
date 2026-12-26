import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/active_items.dart';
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

// The items that take one of the free places: a finished single task takes none (user choice).
Future<List<ActionItem>> itemsTakingAPlace(AppDatabase database) async {
  final items = await liveItems(database).get();
  final done =
      await (database.select(database.entries)..where(
            (entry) =>
                entry.deletedAt.isNull() &
                entry.status.equalsValue(ItemStatus.done) &
                entry.actionId.isIn(_taskIds(items)),
          ))
          .get();
  final finished = finishedTasks(items, done);
  return [
    for (final item in items)
      if (!finished.contains(item.actionId)) item,
  ];
}

// Whether a Free user has no room for one more item.
Future<bool> isAtFreeLimit(AppDatabase database) async =>
    (await itemsTakingAPlace(database)).length >= freeItemLimit;

// Saves the items a user chose to stay open once Pro has ended.
Future<void> keepItems(AppDatabase database, Set<String> actionIds) =>
    database.batch(
      (batch) => batch
        ..deleteWhere(database.itemLocks, (lock) => lock.isLocked.not())
        ..insertAll(database.itemLocks, [
          for (final actionId in actionIds)
            ItemLocksCompanion.insert(actionId: actionId, isLocked: false),
        ], mode: InsertMode.insertOrReplace),
    );

Iterable<String> _taskIds(List<ActionItem> items) => [
  for (final item in items)
    if (item.kind == ActionKind.oneOff) item.actionId,
];

// The items that are locked for a Free user, whatever the plan is now.
Future<Set<String>> itemsOverFreeLimit(AppDatabase database) async {
  final items = await liveItems(database).get();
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
