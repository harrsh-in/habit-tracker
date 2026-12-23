import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/core/widgets/month_row.dart';
import 'package:habit_tracker/core/widgets/status_cell.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/plans/habit_card.dart';
import 'package:habit_tracker/features/plans/plans_screen.dart';
import 'package:habit_tracker/features/plans/sort_tasks.dart';
import 'package:habit_tracker/features/plans/task_card.dart';
import 'package:material_ui/material_ui.dart';

import 'habit_fixtures.dart';
import 'pump_today.dart';

final _now = today();
final _lastMonth = DateTime(_now.year, _now.month - 1);

// The Plans tab with one daily item that starts today unless [start] is given.
Future<void> _pumpPlans(
  WidgetTester tester, {
  ActionKind kind = ActionKind.habit,
  DateTime? start,
}) async {
  await pumpToday(tester, routed: true);
  await addItem(tester, kind: kind, start: start);
  await _openPlans(tester);
}

Future<void> _openPlans(WidgetTester tester) async {
  await tester.tap(find.text('Plans'));
  await loadDatabase(tester);
}

final _tiles = find.descendant(
  of: find.byType(HabitCard),
  matching: find.byType(DateTile),
);

// The tile of a date in the shown month.
Finder _day(int date) => _tiles.at(date - 1);

Color? _outline(WidgetTester tester, int date) =>
    tester.widget<DateTile>(_day(date)).outline;

Iterable<StatusCell> _cells(WidgetTester tester) =>
    tester.widgetList<StatusCell>(find.byType(StatusCell));

void _expectNoneTappable(WidgetTester tester) => expect(
  tester.widgetList<DateTile>(_tiles).every((tile) => tile.onTap == null),
  isTrue,
);

ScrollPosition _scrollAround(WidgetTester tester, Finder finder) =>
    Scrollable.of(tester.element(finder)).position;

// Opens Statistics from the card, checks that it shows [score] for [month], and comes back.
Future<void> _expectSameInStats(
  WidgetTester tester,
  DateTime month,
  String score,
) async {
  expect(find.bySemanticsLabel('Habit score $score'), findsOneWidget);
  await tester.tap(find.byTooltip('Statistics'));
  await loadDatabase(tester);
  expect(find.text(Period.month.titleOf(month)), findsOneWidget);
  expect(
    find.descendant(of: find.byType(ScoreCard), matching: find.text(score)),
    findsOneWidget,
  );
  await tapAndSettle(tester, find.byType(BackButton));
}

void main() {
  testWidgets(
    'a day opens the four statuses, and the choice shows on the card',
    (tester) async {
      await _pumpPlans(tester);
      expect(find.text('Every day'), findsOneWidget);

      var current = 'Pending';
      for (final (label, color) in [
        ('Done', AppColors.light.done),
        ('Fail', AppColors.light.failed),
        ('Skip', AppColors.light.skipped),
        ('Pending', AppColors.light.pending),
      ]) {
        await tapAndSettle(tester, _day(_now.day));
        expect(_cells(tester).map((cell) => cell.label), [
          'Pending',
          'Skip',
          'Done',
          'Fail',
        ]);
        expect(
          _cells(tester).singleWhere((cell) => cell.selected).label,
          current,
        );
        await tapAndLoad(tester, find.text(label));
        expect(find.byType(StatusCell), findsNothing);
        expect(_outline(tester, _now.day), color, reason: label);
        current = label;
      }

      await tapAndSettle(tester, _day(_now.day));
      await tester.tapAt(const Offset(10, 10));
      await loadDatabase(tester);
      expect(_outline(tester, _now.day), AppColors.light.pending);
    },
  );

  testWidgets('only days from the start to today can be tapped', (
    tester,
  ) async {
    await _pumpPlans(tester);
    expect(find.textContaining('%'), findsNothing);
    final tiles = tester.widgetList<DateTile>(_tiles).toList();
    expect(tiles.length, DateUtils.getDaysInMonth(_now.year, _now.month));
    expect(
      [
        for (final (index, tile) in tiles.indexed)
          if (tile.onTap != null) index + 1,
      ],
      [_now.day],
    );
  });

  testWidgets('the month drives the score, the days, Statistics and Calendar', (
    tester,
  ) async {
    await _pumpPlans(tester, start: _lastMonth);
    await tapAndSettle(tester, _day(_now.day));
    await tapAndLoad(tester, find.text('Done'));
    expect(find.bySemanticsLabel('Streak 1'), findsOneWidget);
    // Only today is done. The missed days of last month do not lower the score.
    await _expectSameInStats(tester, _now, '${(100 / _now.day).round()}%');

    await tapAndSettle(tester, find.byTooltip('Previous month'));
    final count = DateUtils.getDaysInMonth(_lastMonth.year, _lastMonth.month);
    expect(find.text(Period.month.titleOf(_lastMonth)), findsOneWidget);
    expect(_tiles, findsNWidgets(count));
    for (final date in [1, 2]) {
      await tapAndSettle(tester, _day(date));
      await tapAndLoad(tester, find.text('Done'));
    }
    await _expectSameInStats(tester, _lastMonth, '${(200 / count).round()}%');

    await tester.tap(find.byTooltip('Calendar'));
    await loadDatabase(tester);
    expect(find.text(monthNames[_lastMonth.month - 1]), findsOneWidget);
  });

  testWidgets('a month ahead shows the days to come, with only Edit', (
    tester,
  ) async {
    final next = DateTime(_now.year, _now.month + 1);
    final start = DateTime(next.year, next.month, 2);
    await _pumpPlans(tester, start: start);
    final startNote = find.text('Starts on ${dateTitle(start, _now)}');
    expect(startNote, findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Streak')), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.text(Period.month.titleOf(next)), findsOneWidget);
    expect(_day(1).hitTestable(), findsOneWidget);
    expect(_outline(tester, 1), isNull);
    expect(_outline(tester, 2), isNotNull);
    _expectNoneTappable(tester);
    expect(find.byTooltip('Calendar'), findsNothing);
    expect(find.byTooltip('Statistics'), findsNothing);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(startNote, findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Previous month'));
    expect(find.byTooltip('Statistics'), findsOneWidget);
  });

  testWidgets('the title picks a month', (tester) async {
    await _pumpPlans(tester);
    await tapAndSettle(tester, find.text(Period.month.titleOf(_now)));
    await tapAndSettle(tester, find.byTooltip('Previous year'));
    await tapAndSettle(tester, find.text('Mar'));
    final picked = DateTime(_now.year - 1, 3);
    expect(find.text(Period.month.titleOf(picked)), findsOneWidget);
    // Before the start of the habit every day is faint and cannot be tapped.
    _expectNoneTappable(tester);
  });

  testWidgets('a swipe over the title moves a month, below it a tab', (
    tester,
  ) async {
    await _pumpPlans(tester);
    final title = Period.month.titleOf(_now);
    await swipeAndSettle(tester, find.text(title), toLeft: false);
    expect(find.text(Period.month.titleOf(_lastMonth)), findsOneWidget);

    // The days of a card scroll, and keep the tab.
    await swipeAndSettle(tester, find.byType(MonthRow), toLeft: true);
    expect(habitTabIndex(tester), 0);
    await swipeAndSettle(tester, find.text('Test 1'), toLeft: true);
    expect(habitTabIndex(tester), 1);
    await swipeAndSettle(
      tester,
      find.text('No recurring tasks yet.'),
      toLeft: false,
    );
    expect(find.text('Test 1'), findsOneWidget);
    // There is no tab before the first.
    await swipeAndSettle(tester, find.text('Test 1'), toLeft: false);
    expect(habitTabIndex(tester), 0);
  });

  testWidgets('each icon of the card opens its tab', (tester) async {
    await _pumpPlans(tester);
    for (final tab in HabitTab.values) {
      await tapAndSettle(tester, find.byTooltip(tab.label));
      expect(find.widgetWithText(AppBar, 'Test 1'), findsOneWidget);
      expect(
        DefaultTabController.of(
          tester.element(find.widgetWithText(Tab, 'Statistics')),
        ).index,
        tab.index,
      );
      await tapAndSettle(tester, find.byType(BackButton));
    }
  });

  testWidgets('each empty tab adds an item of its own kind', (tester) async {
    await pumpToday(tester, routed: true);
    await _openPlans(tester);
    for (final (tab, name) in [
      ('Habits', 'habit'),
      ('Recurring tasks', 'recurring task'),
      ('Single tasks', 'task'),
    ]) {
      await tapAndSettle(tester, find.text(tab));
      expect(find.text('No ${name}s yet.'), findsOneWidget);
      for (final button in [find.text('Add'), find.byTooltip('New $name')]) {
        await tapAndSettle(tester, button);
        expect(find.text('New $name'), findsOneWidget);
        await tapAndSettle(tester, find.byType(CloseButton));
      }
    }
  });

  testWidgets(
    'a recurring task counts the times done, with no streak or score',
    (tester) async {
      await _pumpPlans(tester, kind: ActionKind.recurring);
      expect(find.text('No habits yet.'), findsOneWidget);
      await tapAndSettle(tester, find.text('Recurring tasks'));
      expect(find.bySemanticsLabel('Times completed 0'), findsOneWidget);

      await tapAndSettle(tester, _day(_now.day));
      await tapAndLoad(tester, find.text('Done'));
      expect(find.bySemanticsLabel('Times completed 1'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Streak|score')), findsNothing);

      await tapAndSettle(tester, find.byTooltip('Previous month'));
      expect(find.bySemanticsLabel('Times completed 0'), findsOneWidget);

      // A month ahead has no numbers.
      for (var taps = 0; taps < 2; taps++) {
        await tapAndSettle(tester, find.byTooltip('Next month'));
      }
      expect(find.bySemanticsLabel(RegExp('Times completed')), findsNothing);
    },
  );

  testWidgets('a hidden tab is not rebuilt, and is up to date when opened', (
    tester,
  ) async {
    await _pumpPlans(tester, kind: ActionKind.recurring);
    final card = find.byType(HabitCard, skipOffstage: false);
    await tapAndSettle(tester, find.text('Recurring tasks'));
    await tapAndSettle(tester, find.text('Habits'));
    final hidden = tester.widget(card);

    final item = (await tester.runAsync(
      testDatabase.select(testDatabase.actions).getSingle,
    ))!;
    await tester.runAsync(
      () =>
          saveEntry(testDatabase, item.actionId, _now, status: ItemStatus.done),
    );
    await loadDatabase(tester);
    expect(tester.widget(card), same(hidden));

    await tester.tap(find.text('Recurring tasks'));
    await loadDatabase(tester);
    expect(find.bySemanticsLabel('Times completed 1'), findsOneWidget);
  });

  testWidgets('a single task is Pending or Done, and can be edited', (
    tester,
  ) async {
    await _pumpPlans(tester, kind: ActionKind.oneOff);
    await tapAndSettle(tester, find.text('Single tasks'));
    expect(find.byType(MonthRow), findsNothing);
    expect(find.bySemanticsLabel('Status Pending'), findsOneWidget);

    await tapAndSettle(tester, find.byType(TaskCard));
    expect(_cells(tester).map((cell) => cell.label), ['Pending', 'Done']);
    await tapAndLoad(tester, find.text('Done'));
    expect(find.bySemanticsLabel('Status Done'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Edit'));
    expect(find.text('Edit task'), findsOneWidget);
  });

  testWidgets('a single task of a day ahead cannot be marked yet', (
    tester,
  ) async {
    await _pumpPlans(
      tester,
      kind: ActionKind.oneOff,
      start: DateUtils.addDaysToDate(_now, 1),
    );
    await tapAndSettle(tester, find.text('Single tasks'));
    expect(find.bySemanticsLabel('Status Upcoming'), findsOneWidget);
    await tapAndSettle(tester, find.byType(TaskCard));
    expect(find.byType(StatusCell), findsNothing);
  });

  test('open tasks come first by date, then done ones from the latest', () {
    final logs = [
      habitLog({}, start: '2026-12-20'),
      habitLog({'2026-12-10': ItemStatus.done}, start: '2026-12-10'),
      habitLog({}, start: '2026-12-05'),
      habitLog({'2026-12-15': ItemStatus.done}, start: '2026-12-15'),
      habitLog({}, start: '2026-12-20'),
    ];
    expect(sortTasks(logs), [
      for (final index in [2, 0, 4, 3, 1]) logs[index],
    ]);
  });

  testWidgets('habits that cannot be read show an error', (tester) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await breakRules(tester);
    await _openPlans(tester);
    expect(find.byType(LoadError), findsOneWidget);
  });

  testWidgets(
    'a card that scrolls back into view is full at once, with its days where they were',
    (tester) async {
      await pumpToday(tester, home: const Scaffold(body: PlansScreen()));
      for (var habit = 0; habit < 12; habit++) {
        await addItem(tester);
      }
      final card = find.byType(HabitCard).first;
      final cardHeight = tester.getSize(card).height;
      double daysOffset() => _scrollAround(tester, _tiles.first).pixels;
      await tester.drag(find.byType(MonthRow).first, const Offset(-3000, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(MonthRow).first, const Offset(100, 0));
      await tester.pumpAndSettle();
      final offset = daysOffset();

      final position = _scrollAround(tester, card);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      position.jumpTo(0);
      // One frame only, so nothing can load in between.
      await tester.pump();
      expect(tester.getSize(card).height, cardHeight);
      expect(cardHeight, greaterThan(100));
      expect(daysOffset(), offset);
    },
  );

  testWidgets('the tabs and the cards fit a small phone with large text', (
    tester,
  ) async {
    useLargeText(tester);
    await pumpToday(tester, home: const Scaffold(body: PlansScreen()));
    for (final kind in ActionKind.values) {
      await addItem(tester, kind: kind);
    }
    // A tab loads its cards when it is first opened.
    for (final tab in ['Recurring tasks', 'Single tasks']) {
      await tester.tap(find.text(tab));
      await loadDatabase(tester);
    }
    expect(find.byType(HabitCard, skipOffstage: false), findsNWidgets(2));
    expect(find.byType(TaskCard, skipOffstage: false), findsOneWidget);
    // Each tab is centred in its own third of the screen.
    final third = tester.getSize(find.byType(TabBar)).width / 3;
    for (var index = 0; index < 3; index++) {
      final tab = tester.getRect(find.byType(Tab).at(index));
      expect(tab.center.dx, moreOrLessEquals(third * (index + 0.5)));
      expect(tab.width, lessThanOrEqualTo(third));
    }
    expect(tester.takeException(), isNull);
  });
}
