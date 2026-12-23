import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database_key.dart';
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
  TextColumn get category => text()();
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
@DataClassName('Entry')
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

@DriftDatabase(tables: [Actions, Entries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;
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
