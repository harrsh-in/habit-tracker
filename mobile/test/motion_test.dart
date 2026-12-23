import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_theme.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/features/create/advanced_options.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:habit_tracker/features/create/day_chips.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:habit_tracker/features/today/day_rows.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

void main() {
  testWidgets('a new value fades in, the same value does not', (tester) async {
    Future<double> opacityOf(int value) async {
      await tester.pumpWidget(
        FadeOnChange(value: value, child: const SizedBox()),
      );
      return tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
    }

    expect(await opacityOf(1), 1);
    expect(await opacityOf(1), 1);
    expect(await opacityOf(2), 0);
    await tester.pump();
    await tester.pump(slideDuration);
    expect(await opacityOf(2), 1);
  });

  testWidgets('a screen opens with a transition', (tester) async {
    await pumpToday(tester, routed: true);
    await tester.pumpAndSettle();
    unawaited(
      GoRouter.of(tester.element(find.byType(TodayScreen))).push('/new'),
    );
    await tester.pump();
    await tester.pump(fadeDuration);
    final route = ModalRoute.of(tester.element(find.byType(CreateScreen)));
    expect(route?.animation?.value, allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(route?.animation?.value, 1);
  });

  testWidgets('a tab icon fades to its selected icon', (tester) async {
    await pumpToday(tester, routed: true);
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(fadeDuration);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.settings_outlined), findsNothing);
  });

  testWidgets('a new row grows in, a deleted one shrinks away', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    final rows = find.descendant(
      of: find.byType(DayRows),
      matching: find.byType(SizeTransition),
    );
    final height = tester.getSize(rows).height;

    // Makes the change, then checks that one of the [count] rows is part of its full height.
    Future<void> expectHalfway(
      int count,
      Future<void> Function() change,
    ) async {
      await tester.runAsync(() async {
        await change();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      // One frame hands over the new data, the next one starts the motion.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final sizes = [
        for (final element in rows.evaluate()) element.size?.height ?? 0,
      ];
      expect(sizes, hasLength(count));
      expect(sizes.reduce(min), allOf(greaterThan(0), lessThan(height)));
      await tester.pumpAndSettle();
    }

    Future<void> delete(String title) =>
        (testDatabase.update(testDatabase.actions)
              ..where((action) => action.title.equals(title)))
            .write(const ActionsCompanion(deletedAt: Value(1)));

    await expectHalfway(
      2,
      () => saveAction(
        testDatabase,
        title: 'Test 2',
        kind: ActionKind.habit,
        start: today(),
        priority: 1,
        category: 'Learning',
        recurrence: const Recurrence(),
      ),
    );
    expect(rows, findsNWidgets(2));
    await expectHalfway(2, () => delete('Test 1'));
    expect(find.text('Test 1'), findsNothing);
    expect(find.text('Test 2'), findsOneWidget);

    // The last row shrinks too, while the empty text fades in.
    await expectHalfway(1, () => delete('Test 2'));
    expect(rows, findsNothing);
    expect(find.text('Nothing on this day.'), findsOneWidget);
  });

  testWidgets('advanced options grow in and shrink away with their rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: AdvancedOptions(
              children: [SizedBox(height: rowHeight, child: Text('Start'))],
            ),
          ),
        ),
      ),
    );
    final options = find.byType(AdvancedOptions);
    final closed = tester.getSize(options).height;

    // The row is on screen at part of its height, both ways.
    Future<void> expectHalfway() async {
      await tester.tap(find.text('Advanced options'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Start'), findsOneWidget);
      expect(
        tester.getSize(options).height,
        allOf(greaterThan(closed), lessThan(closed + rowHeight)),
      );
      await tester.pumpAndSettle();
    }

    await expectHalfway();
    expect(tester.getSize(options).height, closed + rowHeight);
    await expectHalfway();
    expect(find.text('Start'), findsNothing);
    expect(tester.getSize(options).height, closed);
  });

  testWidgets('a picked day grows in, a removed one shrinks away', (
    tester,
  ) async {
    Future<void> pumpDays(List<int> days) => tester.pumpWidget(
      MaterialApp(
        home: DayChips(
          days: days,
          label: (day) => 'Day $day',
          onRemove: (_) {},
          onAdd: () {},
        ),
      ),
    );
    double widthOf(int day) => tester.getSize(find.byKey(ValueKey(day))).width;

    await pumpDays([1]);
    final width = widthOf(1);
    expect(width, greaterThan(0));

    await pumpDays([1, 2]);
    expect(widthOf(1), width);
    expect(widthOf(2), 0);
    await tester.pumpAndSettle();
    expect(widthOf(2), width);

    await pumpDays([2]);
    await tester.pump(fadeDuration);
    expect(widthOf(1), allOf(greaterThan(0), lessThan(width)));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsNothing);
  });

  test('a theme change blends the app colors', () {
    final halfway = ThemeData.lerp(
      appTheme(Brightness.light),
      appTheme(Brightness.dark),
      0.5,
    ).extension<AppColors>();
    expect(
      halfway?.text,
      Color.lerp(AppColors.light.text, AppColors.dark.text, 0.5),
    );
  });
}
