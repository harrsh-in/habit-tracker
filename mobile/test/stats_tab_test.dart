import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/habit/status_shield.dart';
import 'package:material_ui/material_ui.dart' show Text;

import 'pump_today.dart';

void main() {
  testWidgets('shows the score, streaks, counts and the timeline', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    expect(find.text('0 DAYS'), findsNWidgets(2));
    expect(find.byType(StatusShield), findsNothing);

    await tester.runAsync(
      () async => saveEntry(
        testDatabase,
        (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
        today(),
        status: ItemStatus.done,
      ),
    );
    await loadDatabase(tester);
    // One done day gives a score of 5, and a streak and a best of 1 day.
    expect(
      find.descendant(of: find.byType(ScoreCard), matching: find.text('5')),
      findsOneWidget,
    );
    // Only the running streak is green.
    expect(
      tester
          .widgetList<Text>(find.text('1 DAY'))
          .map((text) => text.style?.color),
      [AppColors.light.done, null],
    );
    for (final label in ['Current', 'Best', 'This week', 'This month', 'All']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(StatusShield), findsOneWidget);
  });

  testWidgets('the bar chart switches period, and the donut counts days', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await tester.runAsync(
      () async => saveEntry(
        testDatabase,
        (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
        today(),
        status: ItemStatus.done,
      ),
    );
    await openHabitFromSheet(tester, HabitTab.stats);
    List<double> bars() => [
      for (final group
          in tester.widget<BarChart>(find.byType(BarChart)).data.barGroups)
        group.barRods.single.toY,
    ];
    final year = today().year;

    // Month: 12 bars for this year, one done day in this month.
    expect(bars().length, 12);
    expect(bars()[today().month - 1], 1);
    await tapAndSettle(tester, find.byTooltip('Next period'));
    expect(find.text('${year + 1}'), findsOneWidget);
    expect(bars().every((bar) => bar == 0), isTrue);
    await tapAndSettle(tester, find.byTooltip('Previous period'));

    await tapAndSettle(tester, find.text('Week'));
    expect(find.text('${monthNames[today().month - 1]} $year'), findsOneWidget);
    expect(bars().fold<double>(0, (sum, bar) => sum + bar), 1);
    await tapAndSettle(tester, find.byTooltip('Next period'));
    expect(bars().every((bar) => bar == 0), isTrue);

    await tapAndSettle(tester, find.text('Year'));
    expect(find.text('All years'), findsOneWidget);
    expect(bars(), [1]);

    final sections = tester
        .widget<PieChart>(find.byType(PieChart))
        .data
        .sections;
    expect(sections.length, 1);
    expect(find.text('Skipped'), findsOneWidget);
  });

  testWidgets('the timeline opens on today, the arrows change the month', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await tester.runAsync(
      () async => saveEntry(
        testDatabase,
        (await testDatabase.select(testDatabase.actions).getSingle()).actionId,
        today(),
        status: ItemStatus.failed,
      ),
    );
    await openHabitFromSheet(tester, HabitTab.stats);
    expect(find.byType(StatusShield), findsOneWidget);
    // Today is scrolled into view: the month is wider than the row, which runs from 24 to 776 on the 800 px screen.
    expect(
      tester
          .getCenter(
            find.byWidgetPredicate(
              (widget) => widget is DateTile && widget.today,
            ),
          )
          .dx,
      inInclusiveRange(24, 776),
    );

    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.byType(StatusShield), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Previous month'));
    expect(find.byType(StatusShield), findsOneWidget);
  });
}
