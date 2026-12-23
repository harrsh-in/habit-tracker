import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/habit/all_time_card.dart';
import 'package:habit_tracker/features/habit/habit_log_provider.dart';
import 'package:habit_tracker/features/habit/habit_provider.dart';
import 'package:habit_tracker/features/habit/habit_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

final _titleField = find.widgetWithText(TextField, 'Test 1');

void main() {
  test('an unknown tab name opens the calendar', () {
    expect(HabitTab.parse('stats'), HabitTab.stats);
    expect(HabitTab.parse('nope'), HabitTab.calendar);
    expect(HabitTab.parse(null), HabitTab.calendar);
  });

  testWidgets('each sheet icon opens the habit screen on its tab', (
    tester,
  ) async {
    final container = await pumpToday(tester, routed: true);
    await addItem(tester);
    final item = (await tester.runAsync(
      () => testDatabase.select(testDatabase.actions).getSingle(),
    ))!;

    for (final tab in HabitTab.values) {
      await openHabitFromSheet(tester, tab);
      expect(find.text('Reminders'), findsNothing);
      expect(habitTabIndex(tester), tab.index);
      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.byType(TabBar), findsNothing);
      // Leaving the screen stops its queries.
      expect(container.read(habitProvider(item.actionId).exists), isFalse);
      expect(container.read(habitLogProvider(item).exists), isFalse);
    }
  });

  testWidgets('a recurring task has the same tabs, with no streak or score', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester, kind: ActionKind.recurring);
    await openHabitFromSheet(tester, HabitTab.calendar);
    expect(find.byType(MonthGrid), findsOneWidget);

    await tapAndSettle(tester, find.widgetWithText(Tab, 'Statistics'));
    expect(find.byType(AllTimeCard), findsOneWidget);
    expect(find.text('Habit score'), findsNothing);
  });

  testWidgets('a habit that cannot be read shows an error on its tabs', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.calendar);
    await breakRules(tester);
    expect(find.byType(LoadError), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(Tab, 'Statistics'));
    expect(find.byType(LoadError), findsOneWidget);
  });

  testWidgets('a habit that never loads shows an error and a way back', (
    tester,
  ) async {
    final container = await pumpToday(tester, routed: true);
    await tester.runAsync(
      () => testDatabase.customStatement('DROP TABLE actions'),
    );
    unawaited(container.read(routerProvider).push('/habit/unknown'));
    // The screen under it lost its list too, so only the top one is checked.
    await loadDatabase(tester);
    expect(
      find.descendant(
        of: find.byType(HabitScreen),
        matching: find.byType(LoadError),
      ),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(HabitScreen), findsNothing);
  });

  testWidgets('swiping a habit left opens its Edit tab, filled in', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);

    await tester.drag(find.text('Test 1'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(habitTabIndex(tester), HabitTab.edit.index);
    expect(_titleField, findsOneWidget);
  });

  testWidgets('the Edit tab keeps its edits, asks before leaving, then saves', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.edit);
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: _titleField,
              matching: find.byType(EditableText),
            ),
          )
          .focusNode
          .hasFocus,
      isFalse,
    );

    await tester.enterText(_titleField, 'Renamed');
    await tapAndSettle(tester, find.widgetWithText(Tab, 'Calendar'));
    await tapAndSettle(tester, find.widgetWithText(Tab, 'Edit'));
    expect(find.widgetWithText(TextField, 'Renamed'), findsOneWidget);

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.text('Discard changes?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Keep editing'));

    await tapAndLoad(tester, find.text('Save'));
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Renamed'), findsOneWidget);
  });

  testWidgets('deleting from the Edit tab closes the screen', (tester) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.edit);

    await tester.ensureVisible(find.text('Delete habit'));
    await tapAndSettle(tester, find.text('Delete habit'));
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    // The screen keeps its content while it slides away.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(fadeDuration);
    expect(find.byType(TabBar), findsOneWidget);

    await loadDatabase(tester);
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Test 1'), findsNothing);
  });
}
