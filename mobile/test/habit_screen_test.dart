import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/features/today/sheet_icon_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

int _tabIndex(WidgetTester tester) =>
    DefaultTabController.of(tester.element(find.byType(TabBar))).index;

final _titleField = find.widgetWithText(TextField, 'Test 1');

// Taps the row, then the icon of [tab] at the foot of its sheet.
Future<void> _openFromSheet(WidgetTester tester, HabitTab tab) async {
  await tapAndSettle(tester, find.text('Test 1'));
  await tapAndSettle(
    tester,
    find
        .descendant(of: find.byType(SheetIconBar), matching: find.byType(Icon))
        .at(tab.index),
  );
}

void main() {
  test('an unknown tab name opens the calendar', () {
    expect(HabitTab.parse('stats'), HabitTab.stats);
    expect(HabitTab.parse('nope'), HabitTab.calendar);
    expect(HabitTab.parse(null), HabitTab.calendar);
  });

  testWidgets('each sheet icon opens the habit screen on its tab', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);

    for (final tab in HabitTab.values) {
      await _openFromSheet(tester, tab);
      expect(find.text('Reminders'), findsNothing);
      expect(_tabIndex(tester), tab.index);
      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.byType(TabBar), findsNothing);
    }
  });

  testWidgets('swiping a habit left opens its Edit tab, filled in', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);

    await tester.drag(find.text('Test 1'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), HabitTab.edit.index);
    expect(_titleField, findsOneWidget);
  });

  testWidgets('the Edit tab keeps its edits, asks before leaving, then saves', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await _openFromSheet(tester, HabitTab.edit);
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
    await _openFromSheet(tester, HabitTab.edit);

    await tester.ensureVisible(find.text('Delete habit'));
    await tapAndSettle(tester, find.text('Delete habit'));
    await tapAndLoad(
      tester,
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Test 1'), findsNothing);
  });
}
