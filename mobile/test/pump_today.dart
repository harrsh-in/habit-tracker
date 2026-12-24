import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:nudge/features/today/sheet_icon_bar.dart';
import 'package:nudge/features/today/today_screen.dart';

import 'close_database.dart';

late AppDatabase testDatabase;

// The list reads the database, so every pump gets a fresh in-memory one. [routed] runs the real router, for what leaves the Today screen. Without it only [home] is built.
Future<ProviderContainer> pumpToday(
  WidgetTester tester, {
  bool routed = false,
  Widget home = const TodayScreen(),
}) async {
  testDatabase = AppDatabase(NativeDatabase.memory());
  final database = testDatabase;
  addTearDown(() => closeDatabase(tester, database));
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(testDatabase)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: routed
          ? MaterialApp.router(routerConfig: container.read(routerProvider))
          : MaterialApp(home: home),
    ),
  );
  return container;
}

// Adds a daily item called "Test 1" that starts today unless [start] is given: a habit unless [kind] says otherwise, in km when it has a [target].
Future<void> addItem(
  WidgetTester tester, {
  ActionKind kind = ActionKind.habit,
  DateTime? start,
  double? target,
}) async {
  await tester.runAsync(
    () => saveAction(
      testDatabase,
      title: 'Test 1',
      kind: kind,
      start: start ?? today(),
      priority: defaultPriority,
      categoryId: 'study',
      recurrence: const Recurrence(),
      target: target,
      unit: target == null ? null : 'km',
    ),
  );
  await loadDatabase(tester);
}

// Makes every stored repeat rule unreadable, as corrupt data would be.
Future<void> breakRules(WidgetTester tester) async {
  await tester.runAsync(
    () => testDatabase
        .update(testDatabase.actions)
        .write(const ActionsCompanion(recurrenceRule: Value('{"type":"x"}'))),
  );
  await loadDatabase(tester);
}

// Makes every [write] to [table] fail, as a full or locked disk would.
Future<void> failWrites(
  WidgetTester tester,
  String write,
  String table, {
  AppDatabase? database,
}) => tester.runAsync(
  () => (database ?? testDatabase).customStatement(
    "CREATE TRIGGER refuse BEFORE $write ON $table BEGIN SELECT RAISE(ABORT, 'refused'); END",
  ),
);

// A tall screen, so a long list builds every row.
void useTallScreen(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(800, 2000);
  addTearDown(tester.view.reset);
}

// A small phone with the text size at 200%, held upright unless [size] says otherwise.
void useLargeText(WidgetTester tester, {Size size = const Size(360, 640)}) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

// The size of a small phone held sideways, for [useLargeText].
const sidewaysPhone = Size(640, 360);

// Taps the "Test 1" row, then the icon of [tab] at the foot of its sheet.
Future<void> openHabitFromSheet(WidgetTester tester, HabitTab tab) async {
  await tapAndSettle(tester, find.text('Test 1'));
  await tapAndSettle(
    tester,
    find
        .descendant(of: find.byType(SheetIconBar), matching: find.byType(Icon))
        .at(tab.index),
  );
}

// The tab the habit screen is showing.
int habitTabIndex(WidgetTester tester) =>
    DefaultTabController.of(tester.element(find.byType(TabBar))).index;

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Swipes over [finder]: to the left is the next month, year or tab, to the right the one before.
Future<void> swipeAndSettle(
  WidgetTester tester,
  Finder finder, {
  required bool toLeft,
}) async {
  await tester.fling(finder, Offset(toLeft ? -200 : 200, 0), 1000);
  await tester.pumpAndSettle();
}

// Taps something that writes to the database, then waits for the write.
Future<void> tapAndLoad(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await loadDatabase(tester);
}

// Waits for the database to answer (real async), then draws the result.
Future<void> loadDatabase(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}
