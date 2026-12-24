import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/day/day_item.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/now_provider.dart';
import 'package:nudge/features/today/item_row.dart';

import 'habit_fixtures.dart';

final _noCategories = categoriesProvider.overrideWithValue(const AsyncData([]));

void main() {
  testWidgets('kind takes the priority color, the default stays grey', (
    tester,
  ) async {
    const colors = AppColors.light;
    for (final (priority, label, color) in [
      (1, 'Habit | P1', colors.failed),
      (2, 'Habit | P2', colors.orange),
      (3, 'Habit | P3', colors.pending),
      (4, 'Habit', colors.muted),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [_noCategories],
          child: MaterialApp(
            home: Scaffold(
              body: ItemRow(
                DayItem(
                  habitItem(priority: priority),
                  date: testToday,
                  today: testToday,
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.widget<Text>(find.text(label)).style?.color, color);
    }
  });

  testWidgets('time shows how near it is', (tester) async {
    const colors = AppColors.light;
    final container = ProviderContainer(
      overrides: [
        _noCategories,
        nowProvider.overrideWithValue(testToday.copyWith(hour: 13, minute: 15)),
      ],
    );
    addTearDown(container.dispose);

    Future<Color?> timeColor(
      String time,
      String label, {
      ItemStatus status = ItemStatus.pending,
      DateTime? day,
    }) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ItemRow(
                DayItem(
                  habitItem(time: time),
                  date: day ?? testToday,
                  today: testToday,
                  entry: entry('2026-12-22', status),
                ),
              ),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.text(label)).style?.color;
    }

    expect(await timeColor('12:44', '12:44 PM'), colors.failed);
    expect(await timeColor('12:45', '12:45 PM'), colors.pending);
    expect(await timeColor('13:45', '1:45 PM'), colors.pending);
    expect(await timeColor('13:46', '1:46 PM'), colors.muted);
    expect(
      await timeColor('12:44', '12:44 PM', status: ItemStatus.done),
      colors.muted,
    );

    // An unmarked item of an old day stays grey.
    expect(
      await timeColor('12:44', '12:44 PM', day: DateTime(2026, 12, 21)),
      colors.muted,
    );
  });
}
