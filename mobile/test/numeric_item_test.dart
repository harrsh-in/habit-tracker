import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/widgets/amount_panel.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/features/habit/amount_card.dart';
import 'package:nudge/features/habit/amount_day.dart';
import 'package:nudge/features/habit/days_card.dart';
import 'package:nudge/features/plans/habit_card.dart';
import 'package:nudge/features/today/item_row.dart';
import 'package:nudge/features/today/selected_date.dart';
import 'package:nudge/features/today/status_disc.dart';

import 'habit_fixtures.dart';
import 'pump_today.dart';

final _panel = find.byType(AmountPanel);
final _field = find.descendant(
  of: find.byType(Dialog),
  matching: find.byType(TextField),
);

Finder _in(Type parent, Finder finder) =>
    find.descendant(of: find.byType(parent), matching: finder);

Future<void> _enter(WidgetTester tester, String text) async {
  await tapAndSettle(tester, _panel);
  await tester.enterText(_field, text);
  await tester.pumpAndSettle();
  await tapAndLoad(tester, find.text('Save'));
}

Future<ActionItem> _theItem(WidgetTester tester) async => (await tester
    .runAsync(testDatabase.select(testDatabase.actions).getSingle))!;

void main() {
  testWidgets('the sheet takes a number and stays open, the row follows', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await tapAndSettle(tester, find.text('Test 1'));
    expect(find.text('0 of 5 km'), findsOneWidget);
    for (final label in ['Pending', 'Done', 'Fail']) {
      expect(find.text(label), findsNothing, reason: label);
    }

    for (final (number, icon) in [
      ('3', Icons.schedule),
      ('5', Icons.check),
      ('7.5', Icons.check),
      ('2', Icons.schedule),
    ]) {
      await _enter(tester, number);
      expect(find.text('$number of 5 km'), findsOneWidget);
      expect(_in(StatusDisc, find.byIcon(icon)), findsOneWidget);
      expect(
        _in(ItemRow, find.text('Test 1  $number of 5 km')),
        findsOneWidget,
      );
    }

    await tapAndSettle(tester, _panel);
    expect(tester.widget<TextField>(_field).controller?.text, '2');
    expect(find.text('Target: 5 km'), findsOneWidget);
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.text('2 of 5 km'), findsOneWidget);

    await _enter(tester, '');
    expect(find.text('0 of 5 km'), findsOneWidget);

    await _enter(tester, '4');
    await tapAndLoad(tester, find.text('Reset entry'));
    expect(_panel, findsNothing);
    expect(_in(StatusDisc, find.byIcon(Icons.schedule)), findsOneWidget);
    expect(_in(ItemRow, find.text('Test 1')), findsOneWidget);

    await tapAndSettle(tester, find.text('Test 1'));
    await tapAndLoad(tester, find.text('Skip'));
    expect(_panel, findsNothing);
    expect(_in(StatusDisc, find.byIcon(Icons.remove)), findsOneWidget);
  });

  testWidgets('plus and minus change the typed number by 1, never below 0', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await tapAndSettle(tester, find.text('Test 1'));
    await tapAndSettle(tester, _panel);

    for (final (button, number) in [
      ('Subtract 1', ''),
      ('Add 1', '1'),
      ('Add 1', '2'),
      ('Subtract 1', '1'),
    ]) {
      await tapAndSettle(tester, find.byTooltip(button));
      expect(tester.widget<TextField>(_field).controller?.text, number);
    }
    await tester.enterText(_field, '0.5');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byTooltip('Subtract 1'));
    expect(tester.widget<TextField>(_field).controller?.text, '0');

    await tapAndSettle(tester, find.byTooltip('Add 1'));
    await tapAndLoad(tester, find.text('Save'));
    expect(find.text('1 of 5 km'), findsOneWidget);
  });

  testWidgets('only a number can be saved, with 2 decimals', (tester) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await tapAndSettle(tester, find.text('Test 1'));
    await tapAndSettle(tester, _panel);

    await tester.enterText(_field, '.');
    await tester.pumpAndSettle();
    expect(find.text('Enter a number, for example 2.5.'), findsOneWidget);
    await tapAndSettle(tester, find.text('Save'));
    expect(find.byType(Dialog), findsOneWidget);

    await tester.enterText(_field, '1.239');
    expect(tester.widget<TextField>(_field).controller?.text, '1.23');
  });

  testWidgets('a number goes up to 1 crore, typed or with plus', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await tapAndSettle(tester, find.text('Test 1'));
    await tapAndSettle(tester, _panel);
    String? typed() => tester.widget<TextField>(_field).controller?.text;

    await tester.enterText(_field, '9999999.5');
    await tester.enterText(_field, '10000000.01');
    expect(typed(), '9999999.5');
    await tester.pumpAndSettle();
    for (var tap = 0; tap < 2; tap++) {
      await tapAndSettle(tester, find.byTooltip('Add 1'));
      expect(typed(), '10000000');
    }
  });

  testWidgets('a day ahead takes no number', (tester) async {
    final container = await pumpToday(tester);
    await addItem(tester, target: 5);
    container
        .read(selectedDateProvider.notifier)
        .select(DateUtils.addDaysToDate(today(), 1));
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Test 1'));
    expect(
      find.text('A number cannot be entered for days ahead yet.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, _panel);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a day of the Plans card takes a number, a skip or a reset', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester, target: 5);
    await tester.tap(find.text('Plans'));
    await loadDatabase(tester);
    final day = _in(HabitCard, find.byType(DateTile)).at(today().day - 1);
    final skipped = find.bySemanticsLabel('${today().day}, Skipped');

    await tapAndSettle(tester, day);
    await _enter(tester, '3');
    expect(_panel, findsNothing);

    await tapAndSettle(tester, day);
    expect(find.text('3 of 5 km'), findsOneWidget);
    await tapAndLoad(tester, find.text('Skip'));
    expect(_panel, findsNothing);
    expect(skipped, findsOneWidget);

    await tapAndSettle(tester, day);
    await tapAndLoad(tester, find.text('Reset entry'));
    expect(_panel, findsNothing);
    expect(skipped, findsNothing);
  });

  testWidgets('the sheet of a past day fits a phone held sideways', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester, target: 5);
    await tester.tap(find.text('Plans'));
    await loadDatabase(tester);
    useLargeText(tester, size: sidewaysPhone);
    await tester.pumpAndSettle();
    final day = _in(HabitCard, find.byType(DateTile)).at(today().day - 1);
    await tester.ensureVisible(day);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, day);
    await tester.ensureVisible(find.text('Reset entry'));
    await tapAndLoad(tester, find.text('Reset entry'));
    expect(_panel, findsNothing);
  });

  testWidgets('Statistics shows the total, the average and a bar per day', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    // The last day of the month before: its number is only in that average and in All time.
    final lastMonth = DateTime(today().year, today().month, 0);
    await addItem(tester, target: 5, start: lastMonth);
    final item = await _theItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    for (final (day, amount) in [(lastMonth, 2.0), (today(), 2000.0)]) {
      await tester.runAsync(
        () => saveAmount(
          testDatabase,
          item.actionId,
          day,
          amount: amount,
          target: 5,
        ),
      );
      // The open list reads again after each save, and the next one waits for it.
      await loadDatabase(tester);
    }

    expect(find.text('2002 km'), findsOneWidget);
    expect(
      _in(AmountCard, find.text('${formatNumber(2000 / today().day)} of 5 km')),
      findsOneWidget,
    );
    expect(
      find.text('Average in ${Period.month.titleOf(lastMonth)}'),
      findsOneWidget,
    );
    expect(_in(AmountCard, find.text('2 km')), findsOneWidget);
    expect(_in(AmountDay, find.text('2K')), findsOneWidget);
    // The bars already show each day.
    expect(find.byType(DaysCard), findsNothing);

    await tapAndSettle(tester, find.text('Year'));
    expect(find.byType(DaysCard), findsOneWidget);
    expect(find.byType(AmountDay), findsNothing);
    expect(_in(AmountCard, find.byType(BarChart)), findsOneWidget);
  });

  testWidgets('some days per week shows the average with no target', (
    tester,
  ) async {
    final weekly = numericLog({
      '2026-12-21': 6,
    }, recurrence: timesPer(1, Period.week));
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: AmountCard(LogSpan(weekly, Period.month, testToday)),
        ),
      ),
    );
    expect(find.text('1.5 km'), findsOneWidget);
    // Nothing is scheduled before December.
    expect(find.textContaining('Average in'), findsNothing);
  });

  testWidgets('tracking and type cannot change once the item is saved', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester, target: 5);
    await openHabitFromSheet(tester, HabitTab.edit);
    await tapAndSettle(tester, find.text('Advanced options'));
    for (final row in ['Tracking', 'Type']) {
      await tapAndSettle(tester, find.text(row));
      expect(find.byType(Dialog), findsNothing, reason: row);
    }
    expect(find.text('Numeric'), findsOneWidget);
  });

  testWidgets('the sheet, the dialog and the bars fit large text', (
    tester,
  ) async {
    useLargeText(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester, target: maxAmount);
    await tapAndSettle(tester, find.text('Test 1'));
    await _enter(tester, '9876543.25');
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(_panel)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plans'));
    await loadDatabase(tester);
    await tester.ensureVisible(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byTooltip('Statistics'));
    // Tall, so every card is built.
    tester.view.physicalSize = const Size(360, 4000);
    await tester.pumpAndSettle();
    expect(find.byType(AmountCard), findsOneWidget);
    await tapAndSettle(tester, find.text('Year'));
    expect(tester.takeException(), isNull);
  });
}
