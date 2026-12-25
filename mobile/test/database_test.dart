import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/activities.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';

import 'habit_fixtures.dart';

void main() {
  late AppDatabase database;
  setUp(() async => database = await habitDatabase());
  tearDown(() => database.close());

  test('the reads of one day use an index, not the whole table', () async {
    for (final (query, index) in [
      (
        database.select(database.entries)
          ..where((entry) => entry.date.equals('2026-12-22')),
        'entries_date',
      ),
      (
        activitiesOf(database, 'h', testToday),
        'activities_action_id_date_changed_at',
      ),
    ]) {
      final context = query.constructQuery();
      final plan = await database
          .customSelect(
            'EXPLAIN QUERY PLAN ${context.sql}',
            variables: context.introducedVariables,
          )
          .getSingle();
      expect(plan.read<String>('detail'), contains('USING INDEX $index'));
    }
  });

  test('an entry of an item that does not exist is refused', () async {
    await expectLater(
      saveEntry(database, 'unknown', testToday),
      throwsException,
    );
    expect(await database.select(database.entries).get(), isEmpty);
  });
}
