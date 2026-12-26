import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database_key.dart';
import 'package:nudge/core/default_categories.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/unlock_database.dart';

part 'database.g.dart';

// A row waits to be sent for as long as `syncedAt` differs from `updatedAt`, so a write only has to move `updatedAt`, as it always does. `deletedAt` keeps a deleted row, so sync can carry the delete.
mixin SyncColumns on Table {
  // coverage:ignore-start
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get syncedAt => integer().nullable()();
  // coverage:ignore-end
}

@DataClassName('ActionItem')
class Actions extends Table with SyncColumns {
  // These getters only describe the table to the code generator. They never run in the app, so they are left out of the coverage report.
  // coverage:ignore-start
  TextColumn get actionId => text()();
  TextColumn get title => text()();
  TextColumn get kind => textEnum<ActionKind>()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get scheduledTime => text().nullable()();
  TextColumn get reminder => textEnum<Reminder>()();
  IntColumn get priority => integer()();
  TextColumn get categoryId => text().references(Categories, #categoryId)();
  RealColumn get target => real().nullable()();
  TextColumn get unit => text().nullable()();
  TextColumn get recurrenceRule => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {actionId};
  // coverage:ignore-end
}

// One row per habit per day. A numeric item also has the number of the day (`amount`) and the target it was judged by, so a later edit of the target leaves old days as they were (user choice). A reset keeps the row as a tombstone (`deletedAt`).
// The index is for the Today list, which reads one date of every item. The primary key covers the reads that start with an item. It is the same key as on the server, so two phones that mark the same day change one entry.
@DataClassName('Entry')
@TableIndex(name: 'entries_date', columns: {#date})
class Entries extends Table with SyncColumns {
  // coverage:ignore-start
  TextColumn get actionId => text().references(Actions, #actionId)();
  TextColumn get date => text()();
  TextColumn get status =>
      textEnum<ItemStatus>().withDefault(const Constant('pending'))();
  TextColumn get note => text().nullable()();
  RealColumn get amount => real().nullable()();
  RealColumn get target => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {actionId, date};
  // coverage:ignore-end
}

// One row each time the status or the number of a day changes, with what it changed to. The row before it, or pending and 0, is what it changed from. Rows are only added.
@DataClassName('Activity')
@TableIndex(
  name: 'activities_action_id_date_changed_at',
  columns: {#actionId, #date, #changedAt},
)
class Activities extends Table {
  // coverage:ignore-start
  TextColumn get activityId => text()();
  TextColumn get actionId => text().references(Actions, #actionId)();
  TextColumn get date => text()();
  TextColumn get status => textEnum<ItemStatus>()();
  RealColumn get amount => real()();
  IntColumn get changedAt => integer()();
  // Null until it is sent.
  IntColumn get syncedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {activityId};
  // coverage:ignore-end
}

// `icon` is a name from `category_icons.dart` and `color` an ARGB number. Not called `Category`, as Flutter has a class of that name.
@DataClassName('ItemCategory')
class Categories extends Table with SyncColumns {
  // coverage:ignore-start
  TextColumn get categoryId => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {categoryId};
  // coverage:ignore-end
}

// The account that the data on this phone was last synced with, and the last change that was read from it. One row, or none before the first sync. It stays when the server ends a login, so the same account goes on where it stopped.
class SyncOwners extends Table {
  // coverage:ignore-start
  TextColumn get userId => text()();
  IntColumn get change => integer()();
  // Where a download that is not finished goes on: the days before `missingBefore` of what changed after `missingAfter`. Both are null otherwise.
  TextColumn get missingBefore => text().nullable()();
  IntColumn get missingAfter => integer().nullable()();
  // Whether the first download has ended. Until then the app shows nothing else (user choice).
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {userId};
  // coverage:ignore-end
}

// The items a Free user cannot open (`isLocked`), and the ones they chose to keep (not locked). Only on this phone, which works it out on its own, so it is not synced.
class ItemLocks extends Table {
  // coverage:ignore-start
  TextColumn get actionId =>
      text().references(Actions, #actionId, onDelete: KeyAction.cascade)();
  BoolColumn get isLocked => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {actionId};
  // coverage:ignore-end
}

@DriftDatabase(
  tables: [Actions, Entries, Activities, Categories, SyncOwners, ItemLocks],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;

  // What the account has a copy of. Each table comes after the ones it belongs to.
  List<TableInfo<Table, Object?>> get syncedTables => [
    categories,
    actions,
    entries,
    activities,
  ];

  // The locks too, as a choice of the items to keep changes what is planned. Leaves out [syncOwners], which every sync writes to, or a sync that fails would start the next one.
  Stream<void> get dataChanges =>
      tableUpdates(TableUpdateQuery.onAllTables([...syncedTables, itemLocks]));

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      // The last write wins, so each write needs a later time than the one before it, also after the clock of the phone was set back.
      for (final TableInfo<Table, Object?> table in [
        actions,
        entries,
        categories,
      ]) {
        final name = table.actualTableName;
        await customStatement(
          'CREATE TRIGGER ${name}_updated_at AFTER UPDATE OF updated_at ON $name WHEN NEW.updated_at <= OLD.updated_at BEGIN UPDATE $name SET updated_at = OLD.updated_at + 1 WHERE rowid = NEW.rowid; END',
        );
      }
      await addDefaultCategories();
    },
    // SQLite ignores the references between tables unless each connection turns them on.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  // Only those that are not there.
  Future<void> addDefaultCategories() => batch(
    (batch) => batch.insertAll(categories, [
      for (final (index, category) in defaultCategories.indexed)
        CategoriesCompanion.insert(
          categoryId: category.categoryId,
          name: category.name,
          icon: category.icon,
          color: category.color.toARGB32(),
          // Its place in the list. New ones come after, as they have a real time.
          createdAt: index,
          updatedAt: 0,
        ),
    ], mode: InsertMode.insertOrIgnore),
  );
}

// The app's encrypted file. The key is read first, as opening needs it.
QueryExecutor _open() => DatabaseConnection.delayed(
  databaseKey().then(
    (key) => driftDatabase(
      name: 'nudge',
      native: DriftNativeOptions(setup: (file) => unlockDatabase(file, key)),
    ),
  ),
);

final databaseProvider = Provider<AppDatabase>((providerRef) {
  final database = AppDatabase();
  providerRef.onDispose(database.close);
  return database;
});
