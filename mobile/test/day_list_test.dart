import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:nudge/features/today/day_rows.dart';
import 'package:nudge/features/today/item_row.dart';
import 'package:nudge/features/today/mark_button.dart';
import 'package:nudge/features/today/selected_date.dart';

import 'pump_today.dart';

DateTime _daysAgo(int days) => DateUtils.addDaysToDate(today(), -days);

Future<void> _add(
  WidgetTester tester,
  String title, {
  ActionKind kind = ActionKind.habit,
  DateTime? start,
  Recurrence recurrence = const Recurrence(),
}) async {
  await tester.runAsync(
    () => saveAction(
      testDatabase,
      title: title,
      kind: kind,
      start: start ?? today(),
      priority: 4,
      categoryId: 'other',
      recurrence: recurrence,
    ),
  );
  await loadDatabase(tester);
}

List<String> _titles(WidgetTester tester) => [
  for (final row in tester.widgetList<ItemRow>(find.byType(ItemRow)))
    row.dayItem.item.title,
];

Finder _disc(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(ItemRow)),
  matching: find.byType(MarkButton),
);

void main() {
  testWidgets('late tasks stay on today, the oldest on top, until done', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    await _add(tester, 'Habit');
    await _add(tester, 'Late 1', kind: ActionKind.oneOff, start: _daysAgo(1));
    await _add(tester, 'Late 2', kind: ActionKind.oneOff, start: _daysAgo(2));
    expect(_titles(tester), ['Late 2', 'Late 1', 'Habit']);
    expect(find.text('0 of 3 done'), findsOneWidget);
    final due = dueOn(_daysAgo(2), today());
    Color? dueColor() => tester.widget<Text>(find.text(due)).style?.color;
    expect(dueColor(), AppColors.light.failed);

    // The sheet is about the day of the task, and shows its status.
    await tapAndSettle(tester, find.text('Late 2'));
    await tapAndLoad(tester, find.text('Done'));
    expect(_titles(tester), ['Late 1', 'Habit', 'Late 2']);
    expect(find.text('1 of 3 done'), findsOneWidget);
    expect(dueColor(), AppColors.light.muted);

    container.read(selectedDateProvider.notifier).select(_daysAgo(2));
    await loadDatabase(tester);
    expect(_titles(tester), ['Late 2']);
    expect(find.text(due), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);

    // Done on an earlier day, it is not on today any more, also when its note changes today.
    final ActionItem(:actionId) = tester
        .widget<ItemRow>(find.byType(ItemRow))
        .dayItem
        .item;
    container.read(selectedDateProvider.notifier).select(today());
    await tester.runAsync(() async {
      await testDatabase
          .update(testDatabase.activities)
          .write(
            ActivitiesCompanion(
              changedAt: Value(_daysAgo(1).millisecondsSinceEpoch),
            ),
          );
      await saveEntry(
        testDatabase,
        actionId,
        _daysAgo(2),
        note: const Value('paid in cash'),
      );
    });
    await loadDatabase(tester);
    expect(_titles(tester), ['Late 1', 'Habit']);
  });

  testWidgets('a finished item moves to the bottom, and back when undone', (
    tester,
  ) async {
    await pumpToday(tester);
    for (final title in ['A', 'B', 'C']) {
      await _add(tester, title);
    }
    for (final (tapped, order) in [
      ('A', ['B', 'C', 'A']),
      ('B', ['C', 'A', 'B']),
      ('B', ['B', 'C', 'A']),
      ('A', ['A', 'B', 'C']),
    ]) {
      await tapAndLoad(tester, _disc(tapped));
      expect(_titles(tester), order);
    }
  });

  testWidgets('a row that moves shrinks away and grows in', (tester) async {
    await pumpToday(tester);
    await _add(tester, 'A');
    await _add(tester, 'B');
    await tester.tap(_disc('A'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(of: find.byType(DayRows), matching: find.text('A')),
      findsNWidgets(2),
    );
    await tester.pumpAndSettle();
    expect(_titles(tester), ['B', 'A']);
  });

  testWidgets('some days per week shows its goal, and rests once it is met', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    // A whole week in the past, so every day of it can be marked.
    final monday = DateUtils.addDaysToDate(
      Period.week.startOf(today()),
      -DateTime.daysPerWeek,
    );
    await _add(
      tester,
      'A',
      start: monday,
      recurrence: const Recurrence(type: RepeatType.times, count: 2),
    );
    await _add(tester, 'B', start: monday);
    expect(find.text('0 of 2 this week'), findsOneWidget);

    for (var day = 0; day < 2; day++) {
      container
          .read(selectedDateProvider.notifier)
          .select(DateUtils.addDaysToDate(monday, day));
      await loadDatabase(tester);
      expect(find.text('$day of 2 that week'), findsOneWidget);
      await tapAndLoad(tester, _disc('A'));
    }
    container
        .read(selectedDateProvider.notifier)
        .select(DateUtils.addDaysToDate(monday, 2));
    await loadDatabase(tester);
    expect(
      tester.widget<Text>(find.text('2 of 2 that week')).style?.color,
      AppColors.light.done,
    );
    expect(_titles(tester), ['B', 'A']);
  });
}
