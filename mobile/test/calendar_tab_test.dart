import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

// How many tiles of the month have this outline color.
int _outlined(WidgetTester tester, Color color) => tester
    .widgetList<DateTile>(find.byType(DateTile))
    .where((tile) => tile.outline == color)
    .length;

void main() {
  testWidgets('days take the color of their status, and notes show', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.calendar);
    const colors = AppColors.light;
    expect(find.text('No notes for this month'), findsOneWidget);
    expect(_outlined(tester, colors.pending), 1);
    expect(_outlined(tester, colors.done), 0);

    await tester.runAsync(
      () async => saveEntry(
        testDatabase,
        (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
        today(),
        status: ItemStatus.done,
        note: const Value('felt good'),
      ),
    );
    await loadDatabase(tester);
    expect(_outlined(tester, colors.done), 1);
    expect(find.bySemanticsLabel('${today().day}, Done'), findsOneWidget);
    expect(find.text('felt good'), findsOneWidget);
  });

  testWidgets(
    'a tap on a day changes its status, off the schedule it does not',
    (tester) async {
      useTallScreen(tester);
      await pumpToday(tester, routed: true);
      await addItem(tester);
      await openHabitFromSheet(tester, HabitTab.calendar);
      const colors = AppColors.light;

      await tapAndSettle(
        tester,
        find.bySemanticsLabel('${today().day}, Not done'),
      );
      await tapAndLoad(tester, find.text('Fail'));
      expect(_outlined(tester, colors.failed), 1);

      // The habit starts today, so the month before has no day to mark.
      await tapAndSettle(tester, find.byTooltip('Previous month'));
      await tapAndSettle(tester, find.text('15'));
      expect(find.text('Fail'), findsNothing);
    },
  );

  testWidgets('the arrows and a swipe change the month and its notes', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.calendar);
    await tester.runAsync(
      () async => saveEntry(
        testDatabase,
        (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
        today(),
        note: const Value('this month'),
      ),
    );
    await loadDatabase(tester);
    expect(find.text('this month'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.text('this month'), findsNothing);
    expect(find.text('No notes for this month'), findsOneWidget);

    await swipeAndSettle(tester, find.byType(MonthGrid), toLeft: false);
    expect(find.text('this month'), findsOneWidget);
    await swipeAndSettle(tester, find.text('this month'), toLeft: false);
    expect(find.text('this month'), findsNothing);
  });

  testWidgets('a tap on the month or the year picks another one', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.calendar);
    final year = today().year;
    await tapAndSettle(tester, find.text(monthNames[today().month - 1]));
    await tapAndSettle(tester, find.byTooltip('Next year'));
    await tapAndSettle(tester, find.text('Mar'));
    expect(find.text('March'), findsOneWidget);
    expect(find.text('${year + 1}'), findsOneWidget);

    // After a year the sheet asks for the month, as on every date picker.
    await tapAndSettle(tester, find.text('${year + 1}'));
    await tapAndSettle(tester, find.text('${year - 1}'));
    await tapAndSettle(tester, find.text('Apr'));
    expect(find.text('April'), findsOneWidget);
    expect(find.text('${year - 1}'), findsOneWidget);

    await tapAndSettle(tester, find.text('April'));
    await tapAndSettle(tester, find.text('CLOSE'));
    expect(find.text('April'), findsOneWidget);
  });
}
