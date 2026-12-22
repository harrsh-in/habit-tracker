import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/features/habit/status_shield.dart';

import 'pump_today.dart';

void main() {
  testWidgets('shows the score, streaks, counts and the timeline', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    expect(find.text('0 DAYS'), findsNWidgets(2));
    expect(find.byType(StatusShield), findsNothing);

    await tester.runAsync(
      () async => saveEntry(
        testDb,
        (await testDb.select(testDb.actions).getSingle()).id,
        today(),
        status: ItemStatus.done,
      ),
    );
    await loadDatabase(tester);
    // One done day gives a score of 5, and a streak and a best of 1 day.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('1 DAY'), findsNWidgets(2));
    for (final label in ['Current', 'Best', 'This week', 'This month', 'All']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(StatusShield), findsOneWidget);
  });

  testWidgets('the arrows move the timeline by two weeks', (tester) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await tester.runAsync(
      () async => saveEntry(
        testDb,
        (await testDb.select(testDb.actions).getSingle()).id,
        today(),
        status: ItemStatus.failed,
      ),
    );
    await openHabitFromSheet(tester, HabitTab.stats);
    expect(find.byType(StatusShield), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.byType(StatusShield), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Previous month'));
    expect(find.byType(StatusShield), findsOneWidget);
  });
}
