import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:nudge/features/today/selected_date.dart';
import 'package:nudge/features/today/sheet_icon_bar.dart';
import 'package:nudge/features/today/today_screen.dart';

import 'test_database.dart';

late AppDatabase testDatabase;

// The list reads the database, so every pump gets a fresh in-memory one. [routed] runs the real router, for what leaves the Today screen. Without it only [home] is built.
Future<ProviderContainer> pumpToday(
  WidgetTester tester, {
  bool routed = false,
  Widget home = const TodayScreen(),
}) async {
  testDatabase = widgetDatabase(tester);
  final container = databaseContainer(testDatabase);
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

// Adds a daily item that starts today unless [start] is given: a habit unless [kind] says otherwise, in km when it has a [target].
Future<void> addItem(
  WidgetTester tester, {
  String title = 'Test 1',
  ActionKind kind = ActionKind.habit,
  DateTime? start,
  int priority = defaultPriority,
  Recurrence recurrence = const Recurrence(),
  ReminderValue? reminder,
  double? target,
}) async {
  await tester.runAsync(
    () => saveAction(
      testDatabase,
      title: title,
      kind: kind,
      start: start ?? today(),
      priority: priority,
      categoryId: 'study',
      recurrence: recurrence,
      reminder: reminder,
      target: target,
      unit: target == null ? null : 'km',
    ),
  );
  await loadDatabase(tester);
}

// The only item of the database.
Future<ActionItem> theItem(WidgetTester tester) async => (await tester.runAsync(
  testDatabase.select(testDatabase.actions).getSingle,
))!;

// Marks [day] of the item [actionId], or of the only one, as the app does elsewhere.
Future<void> markItem(
  WidgetTester tester, {
  String? actionId,
  DateTime? day,
  ItemStatus? status,
  String? note,
}) async {
  final markedId = actionId ?? (await theItem(tester)).actionId;
  await tester.runAsync(
    () => saveEntry(
      testDatabase,
      markedId,
      day ?? today(),
      status: status,
      note: Value.absentIfNull(note),
    ),
  );
  await loadDatabase(tester);
}

// Shows [day] on Today.
Future<void> selectDay(
  WidgetTester tester,
  ProviderContainer container,
  DateTime day,
) async {
  container.read(selectedDateProvider.notifier).select(day);
  await loadDatabase(tester);
}

// [finder] inside a widget of the type [parent].
Finder inside(Type parent, Finder finder) =>
    find.descendant(of: find.byType(parent), matching: finder);

// The text field of the open dialog.
final dialogField = inside(Dialog, find.byType(TextField));

// The app goes to the back, or comes to the front again.
void hideApp(WidgetTester tester) => [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
].forEach(tester.binding.handleAppLifecycleStateChanged);

void resumeApp(WidgetTester tester) => [
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
].forEach(tester.binding.handleAppLifecycleStateChanged);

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

// Types [text] and draws the result.
Future<void> type(WidgetTester tester, Finder finder, String text) async {
  await tester.enterText(finder, text);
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
Future<void> loadDatabase(
  WidgetTester tester, {
  Duration wait = const Duration(milliseconds: 50),
}) async {
  await tester.runAsync(() => Future<void>.delayed(wait));
  await tester.pumpAndSettle();
}
