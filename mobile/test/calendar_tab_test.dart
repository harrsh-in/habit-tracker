import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/widgets/date_tile.dart';

import 'pump_today.dart';

// How many tiles of the month have this outline color.
int _outlined(WidgetTester tester, Color color) => tester
    .widgetList<DateTile>(find.byType(DateTile))
    .where((tile) => tile.outline == color)
    .length;

// The Calendar tab of one habit that starts today.
Future<void> _openCalendar(WidgetTester tester) async {
  useTallScreen(tester);
  await pumpToday(tester, routed: true);
  await addItem(tester);
  await openHabitFromSheet(tester, HabitTab.calendar);
}

void main() {
  testWidgets('days take the color of their status, and notes show', (
    tester,
  ) async {
    await _openCalendar(tester);
    const colors = AppColors.light;
    expect(find.text('No notes for this month'), findsOneWidget);
    expect(_outlined(tester, colors.pendingSolid), 1);
    expect(_outlined(tester, colors.doneSolid), 0);

    await markItem(tester, status: ItemStatus.done, note: 'felt good');
    expect(_outlined(tester, colors.doneSolid), 1);
    expect(find.bySemanticsLabel('${today().day}, Done'), findsOneWidget);
    expect(find.text('felt good'), findsOneWidget);
  });

  testWidgets(
    'a tap on a day changes its status, off the schedule it does not',
    (tester) async {
      await _openCalendar(tester);
      const colors = AppColors.light;

      await tapAndSettle(
        tester,
        find.bySemanticsLabel('${today().day}, Not done'),
      );
      await tapAndLoad(tester, find.text('Fail'));
      expect(_outlined(tester, colors.failedSolid), 1);

      // The habit starts today, so the month before has no day to mark.
      await tapAndSettle(tester, find.byTooltip('Previous month'));
      await tapAndSettle(tester, find.text('15'));
      expect(find.text('Fail'), findsNothing);
    },
  );

  testWidgets('the arrows and a swipe change the month and its notes', (
    tester,
  ) async {
    await _openCalendar(tester);
    await markItem(tester, note: 'this month');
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
    await _openCalendar(tester);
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
