import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';

import 'habit_fixtures.dart';

void main() {
  late AppDatabase database;
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<Entry> theEntry() async =>
      (await database.select(database.entries).get()).single;

  test(
    'saving twice on one day keeps one row and what was not passed',
    () async {
      await saveEntry(database, 'h', testToday, note: const Value('felt good'));
      expect((await theEntry()).status, ItemStatus.pending.name);

      await saveEntry(database, 'h', testToday, status: ItemStatus.done);
      final saved = await theEntry();
      expect((saved.status, saved.note), (ItemStatus.done.name, 'felt good'));
    },
  );

  test(
    'reset clears the mark and the note, and a new mark brings it back',
    () async {
      await saveEntry(
        database,
        'h',
        testToday,
        status: ItemStatus.failed,
        note: const Value('tired'),
      );
      await resetEntry(database, 'h', testToday);
      final reset = await theEntry();
      expect((reset.status, reset.note), (ItemStatus.pending.name, null));
      expect(reset.deletedAt, isNotNull);

      await saveEntry(database, 'h', testToday, status: ItemStatus.skipped);
      final back = await theEntry();
      expect((back.status, back.deletedAt), (ItemStatus.skipped.name, null));
    },
  );
}
