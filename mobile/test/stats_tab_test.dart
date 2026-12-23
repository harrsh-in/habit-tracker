import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/features/habit/longest_streak_card.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/habit/status_ring.dart';
import 'package:habit_tracker/features/habit/status_shield.dart';
import 'package:habit_tracker/features/habit/year_day.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

// The first of this month, two years back, so there is always a year and a month before this one.
final _start = DateTime(today().year - 2, today().month);

String _monthTitle(DateTime month) =>
    '${monthNames[month.month - 1]} ${month.year}';

final _thisMonth = _monthTitle(today());

Future<void> _mark(WidgetTester tester, DateTime day, ItemStatus status) async {
  await tester.runAsync(
    () async => saveEntry(
      testDatabase,
      (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
      day,
      status: status,
    ),
  );
  await loadDatabase(tester);
}

// Opens the Statistics tab of an item with one mark on today.
Future<void> _openStats(
  WidgetTester tester, {
  DateTime? start,
  ActionKind kind = ActionKind.habit,
  ItemStatus status = ItemStatus.done,
}) async {
  useTallScreen(tester);
  await pumpToday(tester, routed: true);
  await addItem(tester, start: start, kind: kind);
  await _mark(tester, today(), status);
  await openHabitFromSheet(tester, HabitTab.stats);
}

Finder _inScore(String text) =>
    find.descendant(of: find.byType(ScoreCard), matching: find.text(text));

List<double> _bars(WidgetTester tester) => [
  for (final group
      in tester.widget<BarChart>(find.byType(BarChart)).data.barGroups)
    group.barRods.single.toY,
];

bool _isEnabled(WidgetTester tester, String tooltip) =>
    tester
        .widget<IconButton>(
          find.ancestor(
            of: find.byTooltip(tooltip),
            matching: find.byType(IconButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  testWidgets('a new habit has no score until a day has a result', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    expect(_inScore('Times completed'), findsOneWidget);

    await _mark(tester, today(), ItemStatus.done);
    expect(_inScore('100%'), findsOneWidget);
    expect(_inScore('1 of 1 day done.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LongestStreakCard),
        matching: find.text('1 DAY'),
      ),
      findsOneWidget,
    );
    // Current and best. Only the running streak is green.
    expect(
      tester
          .widgetList<Text>(find.text('1 day'))
          .map((text) => text.style?.color),
      [AppColors.light.done, null],
    );
  });

  testWidgets('one bar on top drives every card', (tester) async {
    await _openStats(tester, start: _start);
    expect(find.text(_thisMonth), findsOneWidget);
    expect(_bars(tester).length, inInclusiveRange(4, 6));
    expect(_bars(tester).reduce((sum, bar) => sum + bar), 1);
    expect(find.byType(StatusShield), findsOneWidget);
    expect(_isEnabled(tester, 'Next month'), isFalse);

    // Last month has no mark: every day of it is missed.
    await tapAndSettle(tester, find.byTooltip('Previous month'));
    final lastMonth = _monthTitle(DateTime(today().year, today().month - 1));
    expect(find.text(lastMonth), findsOneWidget);
    expect(find.text('Longest streak in $lastMonth'), findsOneWidget);
    expect(_inScore('0%'), findsOneWidget);
    expect(
      find.textContaining('Past days left pending count as failed.'),
      findsOneWidget,
    );
    expect(_bars(tester).every((bar) => bar == 0), isTrue);
    expect(find.byType(StatusShield), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.text(_thisMonth), findsOneWidget);

    await tapAndSettle(tester, find.text('Year'));
    expect(find.text('${today().year}'), findsOneWidget);
    expect(_bars(tester).length, 12);
    expect(_bars(tester)[today().month - 1], 1);
    expect(
      find.byType(YearDay),
      findsNWidgets(
        DateTime(today().year + 1).difference(DateTime(today().year)).inDays,
      ),
    );
    await tapAndSettle(tester, find.byTooltip('Previous year'));
    expect(find.text('${today().year - 1}'), findsOneWidget);
  });

  testWidgets('a tap on the title picks a month or a year', (tester) async {
    await _openStats(tester, start: _start);
    await tapAndSettle(tester, find.text(_thisMonth));
    // The year on top changes the year, then a month is the answer.
    await tapAndSettle(tester, find.text('${today().year}'));
    await tapAndSettle(tester, find.text('${today().year - 1}'));
    await tapAndSettle(tester, find.text('Mar'));
    expect(find.text('March ${today().year - 1}'), findsOneWidget);

    await tapAndSettle(tester, find.text('Year'));
    await tapAndSettle(tester, find.text('${today().year - 1}'));
    await tapAndSettle(tester, find.text('${today().year - 2}'));
    expect(find.text('${today().year - 2}'), findsOneWidget);
    // Years before the start can be opened too. They are empty, and a note says why.
    await tapAndSettle(tester, find.byTooltip('Previous year'));
    expect(find.text('${today().year - 3}'), findsOneWidget);
    expect(
      find.text(
        'Started on ${dateTitle(_start, today())}. There is nothing to show before that.',
      ),
      findsOneWidget,
    );
    expect(_inScore('0'), findsNWidgets(5));
    await tapAndSettle(tester, find.byTooltip('Next year'));

    await tapAndSettle(tester, find.text('${today().year - 2}'));
    await tapAndSettle(tester, find.text('THIS YEAR'));
    expect(find.text('${today().year}'), findsOneWidget);
  });

  testWidgets('the days open on today', (tester) async {
    await _openStats(tester);
    // The month is wider than the row, which runs from 16 to 784 on the 800 px screen.
    expect(
      tester
          .getCenter(
            find.byWidgetPredicate(
              (widget) => widget is DateTile && widget.today,
            ),
          )
          .dx,
      inInclusiveRange(16, 784),
    );
  });

  testWidgets('a habit that starts today can still open the past', (
    tester,
  ) async {
    await _openStats(tester);
    await tapAndSettle(tester, find.text('Year'));
    // On January 1 the year has no day before the start, so no note.
    expect(
      find.textContaining('Started today.'),
      today() == DateTime(today().year) ? findsNothing : findsOneWidget,
    );
    await tapAndSettle(tester, find.text('${today().year}'));
    await tapAndSettle(tester, find.text('${today().year - 1}'));
    expect(find.text('${today().year - 1}'), findsOneWidget);
  });

  testWidgets('a recurring task shows its count, with no score or streak', (
    tester,
  ) async {
    await _openStats(tester, kind: ActionKind.recurring);
    expect(find.text('Results'), findsOneWidget);
    expect(_inScore('Times completed'), findsOneWidget);
    expect(find.byType(LongestStreakCard), findsNothing);
    expect(find.text('Current streak'), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await _openStats(tester, start: _start, status: ItemStatus.failed);
    tester.view.physicalSize = const Size(360, 3000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Year'));
    expect(find.byType(YearDay), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ring stays visible with no days', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: StatusRing({}, label: '0')),
    );
    expect(
      tester.widget<PieChart>(find.byType(PieChart)).data.sections.length,
      1,
    );
  });

  testWidgets('a habit that has not started says when it does', (tester) async {
    useTallScreen(tester);
    final container = await pumpToday(tester, routed: true);
    final start = DateUtils.addDaysToDate(today(), 3);
    await addItem(tester, start: start);
    final item = (await tester.runAsync(
      () => testDatabase.select(testDatabase.actions).getSingle(),
    ))!;
    container.read(routerProvider).go('/habit/${item.actionId}?tab=stats');
    await loadDatabase(tester);
    expect(find.text('Starts on ${dateTitle(start, today())}'), findsOneWidget);
  });
}
