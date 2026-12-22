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

    for (final page in ['Tasks', 'Calendar']) {
      await _tap(tester, _tab(page));
      expect(find.text(page), findsNWidgets(2));
    }
    await _tap(tester, _tab('Calendar'));
    expect(find.text('Calendar'), findsNWidgets(2));

    await _tap(tester, _tab('Today'));
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('the edit screen with no item goes to Today', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, _tab('Settings'));

    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/edit');
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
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
    ]) {
      await _tap(tester, find.byType(FloatingActionButton));
      await _tap(tester, find.text(label));
      expect(find.text(title), findsOneWidget, reason: label);
      await _tap(tester, find.byType(CloseButton));
    }

    // A one-off task has no create screen yet: the sheet only closes.
    await _tap(tester, find.byType(FloatingActionButton));
    await _tap(tester, find.text('Task'));
    expect(
      find.text('Single instance activity without tracking or statistics.'),
      findsNothing,
    );
    expect(find.textContaining('New '), findsNothing);
  });

  testWidgets('the Add button of an empty day opens the sheet', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Add'));

    expect(find.text('Recurring task'), findsOneWidget);
  });
}
