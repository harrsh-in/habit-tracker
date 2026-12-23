import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/core/widgets/month_row.dart';
import 'package:habit_tracker/core/widgets/status_cell.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/lists/habit_card.dart';
import 'package:habit_tracker/features/lists/lists_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

final _now = today();
final _lastMonth = DateTime(_now.year, _now.month - 1);

// The Lists tab with one daily item that starts today unless [start] is given.
Future<void> _pumpLists(
  WidgetTester tester, {
  ActionKind kind = ActionKind.habit,
  DateTime? start,
}) async {
  await pumpToday(tester, routed: true);
  await addItem(tester, kind: kind, start: start);
  await _openLists(tester);
}

Future<void> _openLists(WidgetTester tester) async {
  await tester.tap(find.text('Lists'));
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
      await _pumpLists(tester);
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
    await _pumpLists(tester);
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
    await _pumpLists(tester, start: _lastMonth);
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

  testWidgets('the title picks a month, never one ahead', (tester) async {
    await _pumpLists(tester);
    final title = Period.month.titleOf(_now);
    // The arrow is disabled on the current month, so nothing moves.
    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.text(title), findsOneWidget);

    await tapAndSettle(tester, find.text(title));
    await tapAndSettle(tester, find.byTooltip('Previous year'));
    await tapAndSettle(tester, find.text('Mar'));
    final picked = DateTime(_now.year - 1, 3);
    expect(find.text(Period.month.titleOf(picked)), findsOneWidget);
    // Before the start of the habit every day is faint and cannot be tapped.
    expect(
      tester.widgetList<DateTile>(_tiles).every((tile) => tile.onTap == null),
      isTrue,
    );
  });

  testWidgets('each icon of the card opens its tab', (tester) async {
    await _pumpLists(tester);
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

  testWidgets('only habits show, and both add buttons open a new habit', (
    tester,
  ) async {
    await _pumpLists(tester, kind: ActionKind.recurring);
    expect(find.text('No habits yet.'), findsOneWidget);

    for (final button in [find.text('Add'), find.byTooltip('New habit')]) {
      await tapAndSettle(tester, button);
      expect(find.text('New habit'), findsOneWidget);
      await tapAndSettle(tester, find.byType(CloseButton));
    }

    for (final label in ['Recurring tasks', 'Single tasks']) {
      await tapAndSettle(tester, find.text(label));
      expect(find.text('Coming soon'), findsOneWidget);
    }
  });

  testWidgets('habits that cannot be read show an error', (tester) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await breakRules(tester);
    await _openLists(tester);
    expect(find.byType(LoadError), findsOneWidget);
  });

  testWidgets(
    'a card that scrolls back into view is full at once, with its days where they were',
    (tester) async {
      await pumpToday(tester, home: const Scaffold(body: ListsScreen()));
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

  testWidgets('the tabs and a card fit a small phone with large text', (
    tester,
  ) async {
    useLargeText(tester);
    await pumpToday(tester, home: const Scaffold(body: ListsScreen()));
    await addItem(tester);
    expect(find.byType(HabitCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
