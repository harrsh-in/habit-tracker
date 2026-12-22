import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'close_database.dart';

late AppDatabase _db;

// The list reads the database, so every pump gets a fresh in-memory one.
// [routed] runs the real router, for what leaves the Today screen.
Future<ProviderContainer> _pumpToday(
  WidgetTester tester, {
  bool routed = false,
}) async {
  _db = AppDatabase(NativeDatabase.memory());
  final db = _db;
  addTearDown(() => closeDatabase(tester, db));
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(_db)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: routed
          ? MaterialApp.router(routerConfig: container.read(routerProvider))
          : const MaterialApp(home: TodayScreen()),
    ),
  );
  return container;
}

Future<void> _addItem(WidgetTester tester) async {
  await tester.runAsync(
    () => saveAction(
      _db,
      title: 'Test 1',
      kind: 'habit',
      start: today(),
      priority: 1,
      category: 'Learning',
      recurrence: const Recurrence(),
    ),
  );
  await _load(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Waits for the database to answer (real async), then draws the result.
Future<void> _load(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester) =>
    _tap(tester, find.byTooltip('Pick date'));

double _middle(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;

void main() {
  final now = today();
  final tomorrow = now.add(const Duration(days: 1));
  final grid = find.byType(MonthGrid);

  testWidgets('list: empty day, then an item with its chips', (tester) async {
    final container = await _pumpToday(tester);
    await _load(tester);
    expect(find.text('Nothing on this day.'), findsOneWidget);

    await tester.runAsync(
      () => saveAction(
        _db,
        title: 'Test 1',
        kind: 'habit',
        start: now,
        priority: 2,
        category: 'Learning',
        recurrence: const Recurrence(),
        reminder: (
          time: const TimeOfDay(hour: 12, minute: 0),
          reminder: Reminder.notification,
        ),
      ),
    );
    await _load(tester);
    expect(find.text('Test 1'), findsOneWidget);
    expect(find.text('Habit'), findsOneWidget);
    expect(find.text('P2'), findsOneWidget);
    expect(find.text('12:00 PM'), findsOneWidget);
    expect(find.text('Nothing on this day.'), findsNothing);

    container
        .read(selectedDateProvider.notifier)
        .select(now.subtract(const Duration(days: 1)));
    await _load(tester);
    expect(find.text('Test 1'), findsNothing);
    expect(find.text('Nothing on this day.'), findsOneWidget);
  });

  testWidgets('list: a one-off task shows only on its own day', (tester) async {
    final container = await _pumpToday(tester);
    await tester.runAsync(
      () => saveAction(
        _db,
        title: 'One time',
        kind: 'one_off',
        start: now,
        priority: 1,
        category: 'Other',
        recurrence: const Recurrence(),
      ),
    );
    await _addItem(tester);
    expect(find.text('One time'), findsOneWidget);
    expect(find.text('Test 1'), findsOneWidget);

    container.read(selectedDateProvider.notifier).select(tomorrow);
    await _load(tester);
    expect(find.text('One time'), findsNothing);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('swiping a row right asks first, deletes it and can undo', (
    tester,
  ) async {
    await _pumpToday(tester);
    await _addItem(tester);

    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    // The row is back in place while the dialog is open.
    expect(tester.getCenter(find.text('Test 1')).dx, lessThan(_middle(tester)));
    await _tap(tester, find.text('Cancel'));
    expect(find.text('Test 1'), findsOneWidget);

    await tester.drag(find.text('Test 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Delete')),
    );
    await _load(tester);
    expect(find.text('Test 1'), findsNothing);
    expect(find.text('Habit deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await _load(tester);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('swiping a row left opens the edit screen, filled in', (
    tester,
  ) async {
    await _pumpToday(tester, routed: true);
    await _addItem(tester);

    await tester.drag(find.text('Test 1'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Test 1',
    );

    await _tap(tester, find.byType(CloseButton));
    expect(find.text('Edit habit'), findsNothing);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('strip opens centred on today, also after a far jump', (
    tester,
  ) async {
    final container = await _pumpToday(tester);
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
    await _pumpToday(tester);
    await _tap(tester, find.text('${tomorrow.day}'));
    expect(find.text('Today'), findsNothing);
    expect(find.text(dateTitle(tomorrow)), findsOneWidget);
  });

  testWidgets('sheet: CLOSE keeps the date, TODAY goes back to today', (
    tester,
  ) async {
    final container = await _pumpToday(tester);
    container.read(selectedDateProvider.notifier).select(tomorrow);
    await tester.pumpAndSettle();

    await _openSheet(tester);
    await _tap(tester, find.text('CLOSE'));
    expect(grid, findsNothing);
    expect(find.text(dateTitle(tomorrow)), findsOneWidget);

    await _openSheet(tester);
    await _tap(tester, find.text('TODAY'));
    expect(grid, findsNothing);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('sheet: pick a year, a month, then a day, and it closes', (
    tester,
  ) async {
    await _pumpToday(tester);
    await _openSheet(tester);
    await _tap(tester, find.text('${now.year}'));
    await _tap(tester, find.text('${now.year + 1}'));
    await _tap(tester, find.text(abbreviate(monthNames[now.month - 1])));
    // First "1" is the 1st of the month; the next month's 1st comes after it.
    await _tap(
      tester,
      find.descendant(of: grid, matching: find.text('1')).first,
    );
    expect(grid, findsNothing);
    expect(
      find.text(dateTitle(DateTime(now.year + 1, now.month))),
      findsOneWidget,
    );
  });
}
