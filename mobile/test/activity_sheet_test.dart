import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/today/activity_row.dart';

import 'pump_today.dart';

Finder _inTimeline(Finder finder) =>
    find.descendant(of: find.byType(ActivityRow), matching: finder);

// Saves [amounts] one by one. The open list reads again after each save, and the next one waits for it.
Future<void> _saveAmounts(WidgetTester tester, List<double> amounts) async {
  final item = (await tester.runAsync(
    testDatabase.select(testDatabase.actions).getSingle,
  ))!;
  for (final amount in amounts) {
    await tester.runAsync(
      () => saveAmount(
        testDatabase,
        item.actionId,
        today(),
        amount: amount,
        target: item.target!,
      ),
    );
    await loadDatabase(tester);
  }
}

// Opens the sheet of the only item, then its activity.
Future<void> _openActivity(WidgetTester tester) async {
  await tapAndSettle(tester, find.textContaining('Test 1'));
  await tester.ensureVisible(find.text('Activity'));
  await tapAndLoad(tester, find.text('Activity'));
}

void main() {
  testWidgets('changes show under their date, the latest on top', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await _saveAmounts(tester, [2]);
    await tester.runAsync(
      () => testDatabase
          .update(testDatabase.activities)
          .write(
            ActivitiesCompanion(
              changedAt: Value(
                DateTime(2025, 3, 4, 20, 42).millisecondsSinceEpoch,
              ),
            ),
          ),
    );
    await _saveAmounts(tester, [3, 5]);
    await tapAndSettle(tester, find.textContaining('Test 1'));
    await tapAndLoad(tester, find.text('Skip'));
    await _openActivity(tester);

    final shown = [
      'Today',
      'Done to Skipped',
      '3 to 5 km',
      '2 to 3 km',
      'Mar 4, 2025',
      '0 to 2 km',
      '8:42 PM',
    ];
    final tops = [
      for (final text in shown)
        tester.getTopLeft(_inTimeline(find.text(text))).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('a task has its activity too, and says when there is none', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester, kind: ActionKind.oneOff);
    await _openActivity(tester);
    expect(find.text('No activity for this day yet.'), findsOneWidget);
  });

  testWidgets('activity that cannot be read says so', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await tester.runAsync(
      () => testDatabase.customStatement('DROP TABLE activities'),
    );
    await _openActivity(tester);
    expect(find.byType(LoadError), findsOneWidget);
  });

  testWidgets('a long timeline scrolls and fits large text', (tester) async {
    useLargeText(tester);
    await pumpToday(tester);
    await addItem(tester, target: 123456789);
    await _saveAmounts(tester, [
      for (var extra = 0; extra < 10; extra++) 98765430.25 + extra,
    ]);
    await _openActivity(tester);
    await tester.ensureVisible(find.text('0 to 98765430.25 km'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
