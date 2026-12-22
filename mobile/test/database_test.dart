import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';

void main() {
  test('creates the actions and entries tables', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.select(db.actions).get(), isEmpty);
    expect(await db.select(db.entries).get(), isEmpty);
  });

  test('upgrading from version 1 adds the entries table', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE actions (
              id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL,
              kind TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT,
              scheduled_time TEXT, reminder TEXT NOT NULL,
              priority INTEGER NOT NULL, category TEXT NOT NULL,
              value_type TEXT NOT NULL, target REAL, unit TEXT,
              recurrence_rule TEXT, status TEXT NOT NULL,
              updated_at INTEGER NOT NULL, deleted_at INTEGER
            )
          ''');
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.entries).get(), isEmpty);
  });
}
