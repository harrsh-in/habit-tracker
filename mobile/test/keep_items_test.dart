import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/pro/keep_choice.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/features/keep_items/keep_banner.dart';
import 'package:nudge/features/keep_items/keep_items_screen.dart';
import 'package:nudge/features/keep_items/keep_row.dart';

import 'fake_phone.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart';
import 'test_database.dart';

const _nothing = 'There is nothing to choose now.';

// A canceled plan whose last paid day is [days] after today.
String _endsIn(int days, {bool isRenewing = false}) => jsonEncode(
  monthlyPro(
    DateUtils.addDaysToDate(today(), days),
    status: 'canceled',
    isRenewing: isRenewing,
  ),
);

final _bannerText = find.textContaining('Nudge Pro ends');

// Today with [habits] habits, named by their place.
Future<ProviderContainer> _pumpHabits(
  WidgetTester tester, {
  String? plan,
  int habits = 7,
}) async {
  fakePhone.stored['entitlement'] = plan ?? _endsIn(2);
  useTallScreen(tester);
  final container = await pumpToday(tester, routed: true);
  for (var index = 0; index < habits; index++) {
    await addItem(tester, title: 'Habit $index');
  }
  return container;
}

Future<void> _openChoice(WidgetTester tester) async {
  await tapAndSettle(tester, _bannerText);
  await loadDatabase(tester);
}

// The row of [title], scrolled into view and tapped.
Future<void> _tapRow(WidgetTester tester, String title) async {
  final row = find.widgetWithText(KeepRow, title);
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tapAndSettle(tester, row);
}

Iterable<KeepRow> _rows(WidgetTester tester) =>
    tester.widgetList<KeepRow>(find.byType(KeepRow));

void main() {
  for (final (name, plan, habits, isShown) in [
    ('8 days before the end', () => _endsIn(7), 6, false),
    ('7 days before the end', () => _endsIn(6), 6, true),
    ('on the last day', () => _endsIn(0), 6, true),
    ('for a renewing plan', () => _endsIn(0, isRenewing: true), 6, false),
    ('for lifetime Pro', () => jsonEncode(lifetimePro), 6, false),
    ('when all items are free', () => _endsIn(0), 5, false),
  ]) {
    testWidgets('the banner $name is ${isShown ? '' : 'not '}shown', (
      tester,
    ) async {
      await _pumpHabits(tester, plan: plan(), habits: habits);
      expect(_bannerText, isShown ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('the banner names the last day', (tester) async {
    await _pumpHabits(tester);
    final last = DateUtils.addDaysToDate(today(), 2);
    expect(find.text('Nudge Pro ends ${fullDate(last)}'), findsOneWidget);
  });

  testWidgets('a closed banner comes back 3 days and 1 day before', (
    tester,
  ) async {
    await _pumpHabits(tester, plan: _endsIn(5));
    Future<void> close() async {
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(KeepBanner),
          matching: find.byTooltip('Close'),
        ),
      );
      expect(_bannerText, findsNothing);
    }

    Future<void> pass(int days) async {
      await tester.pump(Duration(days: days));
      await loadDatabase(tester);
    }

    await close();
    await pass(2);
    expect(_bannerText, findsNothing);
    await pass(1);
    expect(_bannerText, findsOneWidget);
    await close();
    await pass(1);
    expect(_bannerText, findsNothing);
    await pass(1);
    expect(find.text('Nudge Pro ends today'), findsOneWidget);
  });

  testWidgets('five are chosen, and one is cleared to pick another', (
    tester,
  ) async {
    await _pumpHabits(tester);
    // A finished single task takes no place, so it is not offered.
    await addItem(tester, title: 'Bill', kind: ActionKind.oneOff);
    final bill = (await tester.runAsync(
      () => (testDatabase.select(
        testDatabase.actions,
      )..where((action) => action.title.equals('Bill'))).getSingle(),
    ))!;
    await markItem(tester, actionId: bill.actionId, status: ItemStatus.done);
    await _openChoice(tester);
    expect(_rows(tester), hasLength(7));
    expect(_rows(tester).where((row) => row.isKept), hasLength(5));
    expect(
      find.text('5 of 5 chosen. Clear one to pick another.'),
      findsOneWidget,
    );

    final kept = [
      for (final row in _rows(tester))
        if (row.isKept) row.item,
    ];
    final other = _rows(tester).firstWhere((row) => !row.isKept).item;
    await _tapRow(tester, other.title);
    expect(_rows(tester).where((row) => row.isKept), hasLength(5));

    await _tapRow(tester, kept.first.title);
    expect(find.text('4 of 5 chosen'), findsOneWidget);
    await _tapRow(tester, other.title);
    await tapAndLoad(tester, find.text('Save'));

    expect(find.byType(KeepItemsScreen), findsNothing);
    final locks = await tester.runAsync(
      testDatabase.select(testDatabase.itemLocks).get,
    );
    expect(
      {
        for (final lock in locks!)
          if (!lock.isLocked) lock.actionId,
      },
      {for (final item in kept.skip(1)) item.actionId, other.actionId},
    );

    // Once Pro has ended, the choice is what stays open.
    fakePhone.stored.remove('entitlement');
    final locked = await tester.runAsync(() => applyItemLocks(testDatabase));
    expect(locked, contains(kept.first.actionId));
    expect(locked, isNot(contains(other.actionId)));
  });

  testWidgets('a choice the phone cannot keep stays open and says so', (
    tester,
  ) async {
    await _pumpHabits(tester);
    await _openChoice(tester);
    await failWrites(tester, 'INSERT', 'item_locks');
    await tapAndLoad(tester, find.text('Save'));
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(find.byType(KeepItemsScreen), findsOneWidget);
  });

  testWidgets('nothing can be chosen once Pro has ended', (tester) async {
    await _pumpHabits(tester, plan: _endsIn(0));
    await _openChoice(tester);
    await tester.pump(const Duration(days: 1));
    await loadDatabase(tester);
    expect(find.text(_nothing), findsOneWidget);
    expect(find.byType(KeepRow), findsNothing);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('Settings opens the choice, also after the banner was closed', (
    tester,
  ) async {
    final container = await _pumpHabits(tester, plan: _endsIn(20));
    expect(_bannerText, findsNothing);
    container.read(routerProvider).goNamed(AppRoute.settings.name);
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Keep 5 items'));
    await loadDatabase(tester);
    expect(find.byType(KeepRow), findsNWidgets(7));
  });

  testWidgets('the banner and the choice fit large text', (tester) async {
    await _pumpHabits(tester);
    useLargeText(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _openChoice(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(KeepRow, 'Habit 6'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a read that fails says so', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          keepChoiceProvider.overrideWith((_) => Stream.error(Exception())),
        ],
        child: const MaterialApp(home: KeepItemsScreen()),
      ),
    );
    await loadDatabase(tester);
    expect(find.text('Could not load your data.'), findsOneWidget);
  });

  test('a saved choice counts as a change of the data', () async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await database.into(database.actions).insert(habitItem());
    final change = expectLater(database.dataChanges, emits(anything));
    await keepItems(database, {habitItem().actionId});
    await change;
  });
}
