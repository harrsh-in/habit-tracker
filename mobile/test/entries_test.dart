import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';

import 'habit_fixtures.dart';

void main() {
  late AppDatabase database;
  setUp(() async => database = await habitDatabase());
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

  test('a row keeps the time of its last change, a reset too', () async {
    for (final (time, change) in [
      (testToday, () => saveEntry(database, 'h', testToday)),
      (
        testToday.add(const Duration(hours: 1)),
        () => resetEntry(database, 'h', testToday),
      ),
    ]) {
      await withClock(Clock.fixed(time), change);
      expect((await theEntry()).updatedAt, time.millisecondsSinceEpoch);
    }
  });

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
