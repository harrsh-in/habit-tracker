import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'database.g.dart';

@DataClassName('ActionItem')
class Actions extends Table {
  // These getters only describe the table to the code generator. They never
  // run in the app, so they are left out of the coverage report.
  // coverage:ignore-start
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get kind => text()();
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
  Set<Column<Object>> get primaryKey => {id};
  // coverage:ignore-end
}

@DriftDatabase(tables: [Actions])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'habit_tracker'));

  @override
  int get schemaVersion => 1;
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
