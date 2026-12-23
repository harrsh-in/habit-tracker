import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/main.dart';
import 'package:material_ui/material_ui.dart';

import 'close_database.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  // A phone screen: the add sheet does not fit the default wide, short one.
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(() => closeDatabase(tester, database));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const HabitTrackerApp(),
    ),
  );
  // The empty list appears once the database answers (real async).
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

ThemeMode _themeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

void main() {
  testWidgets('tabs switch pages and tapping the open tab keeps it', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // The second tap is on the tab that is already open.
    for (var taps = 0; taps < 2; taps++) {
      await _tap(tester, _tab('Plans'));
      expect(find.text('Plans'), findsNWidgets(2));
    }

    await _tap(tester, _tab('Today'));
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a closing keyboard does not move the tabs', (tester) async {
    await _pumpApp(tester);
    const systemBar = FakeViewPadding(bottom: 24);
    tester.view
      ..viewPadding = systemBar
      ..padding = systemBar;
    await tester.pumpAndSettle();
    List<Rect> layout() => [
      tester.getRect(find.byType(NavigationBar)),
      tester.getRect(find.byType(FloatingActionButton)),
    ];
    final closed = layout();

    // Android drops the padding of the system bar while the keyboard covers it.
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: 300)
      ..padding = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(layout(), closed);
  });

  testWidgets('an address picked by another app never opens a screen', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue = '/settings';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await _pumpApp(tester);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Without their data, and one that does not exist.
    for (final path in ['/edit', '/alarm', '/nowhere']) {
      await _tap(tester, _tab('Settings'));
      GoRouter.of(tester.element(find.byType(NavigationBar))).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget, reason: path);
    }
  });

  testWidgets('settings change the theme mode', (tester) async {
    await _pumpApp(tester);
    expect(_themeMode(tester), ThemeMode.system);

    await _tap(tester, _tab('Settings'));
    expect(find.text('APPEARANCE'), findsOneWidget);
    for (final (label, mode) in [
      ('Dark', ThemeMode.dark),
      ('Light', ThemeMode.light),
      ('System', ThemeMode.system),
    ]) {
      await _tap(tester, find.text(label));
      expect(_themeMode(tester), mode, reason: label);
    }
  });

  testWidgets('the add button offers each kind', (tester) async {
    await _pumpApp(tester);

    for (final (label, title) in [
      ('Habit', 'New habit'),
      ('Recurring task', 'New recurring task'),
      ('Task', 'New task'),
    ]) {
      await _tap(tester, find.byType(FloatingActionButton));
      await _tap(tester, find.text(label));
      expect(find.text(title), findsOneWidget, reason: label);
      await _tap(tester, find.byType(CloseButton));
    }
  });

  testWidgets('the Add button of an empty day opens the sheet', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Add'));

    expect(find.text('Recurring task'), findsOneWidget);
  });
}
