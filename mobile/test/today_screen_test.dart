import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

Future<void> _openSheet(WidgetTester tester) =>
    tapAndSettle(tester, find.byTooltip('Pick date'));

double _middle(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;

void main() {
  final now = today();
  final tomorrow = now.add(const Duration(days: 1));
  final grid = find.byType(MonthGrid);

  testWidgets('list: empty day, then an item with its chips', (tester) async {
    final container = await pumpToday(tester);
    await loadDatabase(tester);
    expect(find.text('Nothing on this day.'), findsOneWidget);

    await tester.runAsync(
      () => saveAction(
        testDatabase,
        title: 'Test 1',
        kind: ActionKind.habit,
        start: now,
        priority: 2,
        categoryId: 'study',
        recurrence: const Recurrence(),
        reminder: (
          time: const TimeOfDay(hour: 12, minute: 0),
          reminder: Reminder.notification,
        ),
      ),
    );
    await loadDatabase(tester);
    expect(find.text('Test 1'), findsOneWidget);
    expect(find.text('Habit | P2'), findsOneWidget);
    expect(find.text('12:00 PM'), findsOneWidget);
    expect(find.text('Nothing on this day.'), findsNothing);

    container
        .read(selectedDateProvider.notifier)
        .select(now.subtract(const Duration(days: 1)));
    await loadDatabase(tester);
    expect(find.text('Test 1'), findsNothing);
    expect(find.text('Nothing on this day.'), findsOneWidget);
  });

  testWidgets('the line above the list counts done items, not skipped ones', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    await loadDatabase(tester);
    expect(find.textContaining(' done'), findsNothing);

    await addItem(tester);
    await addItem(tester);
    expect(find.text('0 of 2 done'), findsOneWidget);

    final items = (await tester.runAsync(
      testDatabase.select(testDatabase.actions).get,
    ))!;
    for (final (item, status, line) in [
      (items.first, ItemStatus.done, '1 of 2 done'),
      (items.last, ItemStatus.skipped, '1 of 1 done'),
    ]) {
      await tester.runAsync(
        () => saveEntry(testDatabase, item.actionId, now, status: status),
      );
      await loadDatabase(tester);
      expect(find.text(line), findsOneWidget);
    }

    container.read(selectedDateProvider.notifier).select(tomorrow);
    await loadDatabase(tester);
    expect(find.textContaining(' done'), findsNothing);
  });

  testWidgets('an item with its goal met is not counted as waiting', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    final start = DateTime(now.year - 1, 6);
    final doneDay = DateTime(now.year - 1, 6, 10);
    await tester.runAsync(
      () => saveAction(
        testDatabase,
        title: 'Once a month',
        kind: ActionKind.habit,
        start: start,
        priority: 4,
        categoryId: 'other',
        recurrence: const Recurrence(
          type: RepeatType.times,
          period: Period.month,
        ),
      ),
    );
    final item = (await tester.runAsync(
      testDatabase.select(testDatabase.actions).getSingle,
    ))!;
    await addItem(tester, start: start);

    Future<void> show(DateTime day) async {
      container.read(selectedDateProvider.notifier).select(day);
      await loadDatabase(tester);
    }

    await show(DateTime(now.year - 1, 6, 15));
    expect(find.text('0 of 2 done'), findsOneWidget);
    await tester.runAsync(
      () => saveEntry(
        testDatabase,
        item.actionId,
        doneDay,
        status: ItemStatus.done,
      ),
    );
    await loadDatabase(tester);
    expect(find.text('0 of 1 done'), findsOneWidget);

    // On the day it was done it still counts.
    await show(doneDay);
    expect(find.text('1 of 2 done'), findsOneWidget);
    await show(DateTime(now.year - 1, 7));
    expect(find.text('0 of 2 done'), findsOneWidget);
  });

  testWidgets('list: data that cannot be read shows an error, not old rows', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);
    await breakRules(tester);
    expect(find.byType(LoadError), findsOneWidget);
    expect(find.text('Test 1'), findsNothing);
  });

  testWidgets('list: a one-off task shows only on its own day', (tester) async {
    final container = await pumpToday(tester);
    await tester.runAsync(
      () => saveAction(
        testDatabase,
        title: 'One time',
        kind: ActionKind.oneOff,
        start: now,
        priority: 1,
        categoryId: 'other',
        recurrence: const Recurrence(),
      ),
    );
    await addItem(tester);
    expect(find.text('One time'), findsOneWidget);
    expect(find.text('Test 1'), findsOneWidget);

    container.read(selectedDateProvider.notifier).select(tomorrow);
    await loadDatabase(tester);
    expect(find.text('One time'), findsNothing);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('the undo of a delete goes away on its own', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tapAndLoad(
      tester,
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('swiping a row right asks first, deletes it and can undo', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);

    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    // The row is back in place while the dialog is open.
    expect(tester.getCenter(find.text('Test 1')).dx, lessThan(_middle(tester)));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.text('Test 1'), findsOneWidget);

    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    await loadDatabase(tester);
    expect(find.text('Test 1'), findsNothing);
    expect(find.text('Habit deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await loadDatabase(tester);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('a delete that fails keeps the row and says so', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await failWrites(tester, 'UPDATE', 'actions');

    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tapAndLoad(
      tester,
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    expect(find.text(saveFailedMessage), findsOneWidget);
    expect(find.text('Habit deleted'), findsNothing);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('a screen reader can name the add button', (tester) async {
    await pumpToday(tester);
    expect(find.byTooltip('New item'), findsOneWidget);
  });

  testWidgets('swiping a one-off task left opens the edit screen, filled in', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester, kind: ActionKind.oneOff);

    await tester.drag(find.text('Test 1'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Test 1',
    );

    await tapAndSettle(tester, find.byType(CloseButton));
    expect(find.text('Edit task'), findsNothing);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('strip opens centred on today, also after a far jump', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    expect(find.text('Today'), findsOneWidget);
    expect(
      tester.getCenter(find.text('${now.day}')).dx,
      closeTo(_middle(tester), 1),
    );

    container
        .read(selectedDateProvider.notifier)
        .select(DateTime(now.year + 10, 6, 15));
    await tester.pumpAndSettle();
    expect(find.text('Jun 15, ${now.year + 10}'), findsOneWidget);
    expect(tester.getCenter(find.text('15')).dx, closeTo(_middle(tester), 1));
  });

  testWidgets('strip fits large text and still glides to the centre', (
    tester,
  ) async {
    useLargeText(tester);
    final container = await pumpToday(tester);
    container.read(selectedDateProvider.notifier).select(tomorrow);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.text('${tomorrow.day}')).dx,
      closeTo(_middle(tester), 1),
    );
  });

  test('selecting a date outside the range clamps it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(selectedDateProvider.notifier);
    notifier.select(DateTime(1999));
    expect(container.read(selectedDateProvider), calendarStart);
    notifier.select(DateTime(3000));
    expect(container.read(selectedDateProvider), calendarEnd);
  });

  testWidgets('tapping a day in the strip selects it', (tester) async {
    await pumpToday(tester);
    await tapAndSettle(tester, find.text('${tomorrow.day}'));
    expect(find.text('Today'), findsNothing);
    expect(find.text(dateTitle(tomorrow, now)), findsOneWidget);
  });

  testWidgets('sheet: CLOSE keeps the date, TODAY goes back to today', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    container.read(selectedDateProvider.notifier).select(tomorrow);
    await tester.pumpAndSettle();

    await _openSheet(tester);
    await tapAndSettle(tester, find.text('CLOSE'));
    expect(grid, findsNothing);
    expect(find.text(dateTitle(tomorrow, now)), findsOneWidget);

    await _openSheet(tester);
    await tapAndSettle(tester, find.text('TODAY'));
    expect(grid, findsNothing);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('sheet: pick a year, a month, then a day, and it closes', (
    tester,
  ) async {
    await pumpToday(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.text('${now.year}'));
    await tapAndSettle(tester, find.text('${now.year + 1}'));
    await tapAndSettle(
      tester,
      find.text(abbreviate(monthNames[now.month - 1])),
    );
    // First "1" is the 1st of the month; the next month's 1st comes after it.
    await tapAndSettle(
      tester,
      find.descendant(of: grid, matching: find.text('1')).first,
    );
    expect(grid, findsNothing);
    expect(
      find.text(dateTitle(DateTime(now.year + 1, now.month), now)),
      findsOneWidget,
    );
  });
}
