import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database_key.dart';
import 'package:habit_tracker/core/default_categories.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/unlock_database.dart';

part 'database.g.dart';

@DataClassName('ActionItem')
class Actions extends Table {
  // These getters only describe the table to the code generator. They never run in the app, so they are left out of the coverage report.
  // coverage:ignore-start
  TextColumn get actionId => text()();
  TextColumn get title => text()();
  TextColumn get kind => textEnum<ActionKind>()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get scheduledTime => text().nullable()();
  TextColumn get reminder => text()();
  IntColumn get priority => integer()();
  TextColumn get categoryId => text().references(Categories, #categoryId)();
  TextColumn get valueType => text()();
  RealColumn get target => real().nullable()();
  TextColumn get unit => text().nullable()();
  TextColumn get recurrenceRule => text().nullable()();
  TextColumn get status => text()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {actionId};
  // coverage:ignore-end
}

// One row per habit per day. `status` is an `ItemStatus` name. A numeric item also has the number of the day (`amount`) and the target it was judged by, so a later edit of the target leaves old days as they were (user choice). A reset keeps the row as a tombstone (`deletedAt`) so sync can carry it.
// The index is for the Today list, which reads one date of every item. The unique key covers the reads that start with an item.
@DataClassName('Entry')
@TableIndex(name: 'entries_date', columns: {#date})
class Entries extends Table {
  // coverage:ignore-start
  TextColumn get entryId => text()();
  TextColumn get actionId => text().references(Actions, #actionId)();
  TextColumn get date => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get note => text().nullable()();
  RealColumn get amount => real().nullable()();
  RealColumn get target => real().nullable()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {actionId, date},
  ];
  // coverage:ignore-end
}

// One row each time the status or the number of a day changes, with what it changed to. The row before it, or pending and 0, is what it changed from. Rows are only added.
@DataClassName('Activity')
@TableIndex(name: 'activities_action_id_date', columns: {#actionId, #date})
class Activities extends Table {
  // coverage:ignore-start
  TextColumn get activityId => text()();
  TextColumn get actionId => text().references(Actions, #actionId)();
  TextColumn get date => text()();
  TextColumn get status => textEnum<ItemStatus>()();
  RealColumn get amount => real()();
  IntColumn get changedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {activityId};
  // coverage:ignore-end
}

// `icon` is a name from `category_icons.dart` and `color` an ARGB number. Not called `Category`, as Flutter has a class of that name.
@DataClassName('ItemCategory')
class Categories extends Table {
  // coverage:ignore-start
  TextColumn get categoryId => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {categoryId};
  // coverage:ignore-end
}

@DriftDatabase(tables: [Actions, Entries, Activities, Categories])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await batch(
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
        ]),
      );
    },
    // SQLite ignores the references between tables unless each connection turns them on.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

// The app's encrypted file. The key is read first, as opening needs it.
QueryExecutor _open() => DatabaseConnection.delayed(
  databaseKey().then(
    (key) => driftDatabase(
      name: 'habit_tracker',
      native: DriftNativeOptions(setup: (file) => unlockDatabase(file, key)),
    ),
  ),
);

final databaseProvider = Provider<AppDatabase>((providerRef) {
  final database = AppDatabase();
  providerRef.onDispose(database.close);
  return database;
});
