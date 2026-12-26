import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/sync/sync_rows.dart';

// Reads the one row of who the data on this phone belongs to, if there is one.
SimpleSelectStatement<$SyncOwnersTable, SyncOwner> syncOwner(
  AppDatabase database,
) => database.select(database.syncOwners);

// The user id of the account that the data on this phone was last synced with.
Future<String?> dataOwner(AppDatabase database) async =>
    (await syncOwner(database).getSingleOrNull())?.userId;

// Whether the user made anything on this phone. The default categories do not count.
Future<bool> hasOwnData(AppDatabase database) async {
  final item = database.select(database.actions)
    ..where((action) => action.deletedAt.isNull())
    ..limit(1);
  final category = database.select(database.categories)
    ..where((category) => category.updatedAt.isBiggerThanValue(0))
    ..limit(1);
  return (await item.get()).isNotEmpty || (await category.get()).isNotEmpty;
}

// Gives the data on this phone to the account [userId], and returns how far it was read from it. For another account than before, every row has to be sent again.
Future<SyncOwner> claimData(AppDatabase database, String userId) =>
    database.transaction(() async {
      final owner = await syncOwner(database).getSingleOrNull();
      if (owner != null && owner.userId == userId) return owner;
      await forgetOwner(database);
      for (final table in database.syncedTables) {
        await database.customUpdate(
          'UPDATE ${table.actualTableName} SET synced_at = NULL',
          updates: {table},
        );
      }
      return database
          .into(database.syncOwners)
          .insertReturning(
            SyncOwnersCompanion.insert(userId: userId, change: 0),
          );
    });

// The data stays, but belongs to no account.
Future<void> forgetOwner(AppDatabase database) =>
    database.delete(database.syncOwners).go();

// Leaves the phone as after the first start: only the default categories. The settings stay.
Future<void> eraseData(AppDatabase database) => database.transaction(() async {
  await forgetOwner(database);
  // Each before what it belongs to.
  for (final table in database.syncedTables.reversed) {
    await database.delete(table).go();
  }
  await database.addDefaultCategories();
});

// Takes away what came from the account [userId], and leaves what was on the phone before the login. Only for a first download: nothing is sent until it ends, so a row with `syncedAt` came from the account. An item or category that a row of the phone needs stays.
Future<void> eraseDownload(AppDatabase database, String userId) =>
    database.transaction(() async {
      // Otherwise no sync has run yet, and `syncedAt` is from another account.
      if (await dataOwner(database) != userId) return;
      await forgetOwner(database);
      await (database.delete(
        database.activities,
      )..where((activity) => activity.syncedAt.isNotNull())).go();
      await (database.delete(
        database.entries,
      )..where((entry) => entry.syncedAt.isNotNull())).go();
      await database.customUpdate(
        'DELETE FROM actions WHERE synced_at IS NOT NULL AND action_id NOT IN (SELECT action_id FROM entries UNION SELECT action_id FROM activities)',
        updates: {database.actions},
      );
      await database.customUpdate(
        'DELETE FROM categories WHERE synced_at IS NOT NULL AND category_id NOT IN (SELECT category_id FROM actions)',
        updates: {database.categories},
      );
      await database.addDefaultCategories();
    });

// For a login of [userId] that the server ended: what was synced with it leaves the phone, so no other account can get it (user choice). What was never sent stays: all of it when the account never synced, and what was on the phone before a first download that has not ended.
Future<void> eraseEndedLogin(AppDatabase database, String userId) async {
  final owner = await syncOwner(database).getSingleOrNull();
  await (owner != null && owner.userId == userId && owner.isDownloaded
      ? eraseData(database)
      : eraseDownload(database, userId));
}

// The next rows to send, at most [maxPushRows]. Each comes after what it belongs to, as the server refuses an entry of an item it does not know.
Future<SyncRows> unsentRows(AppDatabase database) =>
    database.transaction(() async {
      var room = maxPushRows;
      Future<List<Row>> read<Source extends HasResultSet, Row>(
        SimpleSelectStatement<Source, Row> query,
      ) async {
        final rows = await (query..limit(room)).get();
        room -= rows.length;
        return rows;
      }

      Expression<bool> isUnsent(SyncColumns row) =>
          row.syncedAt.isNotExp(row.updatedAt);
      return (
        categories: await read(
          database.select(database.categories)..where(isUnsent),
        ),
        actions: await read(database.select(database.actions)..where(isUnsent)),
        entries: await read(database.select(database.entries)..where(isUnsent)),
        activities: await read(
          database.select(database.activities)
            ..where((activity) => activity.syncedAt.isNull()),
        ),
      );
    });

// Whether something on this phone is still to be sent.
Future<bool> hasUnsent(AppDatabase database) async =>
    !(await unsentRows(database)).isEmpty;

// Marks [rows] as sent, each with the time it had then: a row that changed in the meantime is sent again. [change] is the last change read from the account by now.
Future<void> markSent(
  AppDatabase database,
  SyncRows rows, {
  required int change,
}) => database.batch((batch) {
  for (final row in rows.categories) {
    batch.update(
      database.categories,
      CategoriesCompanion(syncedAt: Value(row.updatedAt)),
      where: (category) => category.categoryId.equals(row.categoryId),
    );
  }
  for (final row in rows.actions) {
    batch.update(
      database.actions,
      ActionsCompanion(syncedAt: Value(row.updatedAt)),
      where: (action) => action.actionId.equals(row.actionId),
    );
  }
  for (final row in rows.entries) {
    batch.update(
      database.entries,
      EntriesCompanion(syncedAt: Value(row.updatedAt)),
      where: (entry) =>
          entry.actionId.equals(row.actionId) & entry.date.equals(row.date),
    );
  }
  for (final row in rows.activities) {
    batch.update(
      database.activities,
      ActivitiesCompanion(syncedAt: Value(row.changedAt)),
      where: (activity) => activity.activityId.equals(row.activityId),
    );
  }
  batch.update(database.syncOwners, SyncOwnersCompanion(change: Value(change)));
});

// Saves what came from the account, and in [place] how far it was read. A row that is newer on this phone stays, and is sent later.
Future<void> savePage(
  AppDatabase database,
  SyncRows rows,
  SyncOwnersCompanion place,
) => database.batch((batch) {
  void save<Source extends SyncColumns, Row>(
    TableInfo<Source, Row> table,
    Insertable<Row> row,
    int updatedAt,
  ) => batch.insert(
    table,
    row,
    onConflict: DoUpdate<Source, Row>(
      (_) => row,
      where: (saved) => saved.updatedAt.isSmallerThanValue(updatedAt),
    ),
  );

  // As companions, which also write the empty columns.
  for (final row in rows.categories) {
    save(database.categories, row.toCompanion(false), row.updatedAt);
  }
  for (final row in rows.actions) {
    save(database.actions, row.toCompanion(false), row.updatedAt);
  }
  for (final row in rows.entries) {
    save(database.entries, row.toCompanion(false), row.updatedAt);
  }
  batch
    ..insertAll(
      database.activities,
      rows.activities,
      mode: InsertMode.insertOrIgnore,
    )
    ..update(database.syncOwners, place);
});
