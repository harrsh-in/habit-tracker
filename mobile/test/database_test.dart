import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';

void main() {
  test('creates the actions and entries tables', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(await database.select(database.actions).get(), isEmpty);
    expect(await database.select(database.entries).get(), isEmpty);
  });
}
