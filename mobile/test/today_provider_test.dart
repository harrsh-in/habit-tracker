import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Widget tests run on a fake clock, so a pump can pass midnight.
  testWidgets('today moves on at midnight, and a selection on today with it', (
    tester,
  ) async {
    final container = ProviderContainer()
      ..listen(selectedDateProvider, (_, _) {});
    final day = container.read(todayProvider);
    final next = DateUtils.addDaysToDate(day, 1);
    await tester.pump(next.difference(clock.now()));
    expect(
      (container.read(todayProvider), container.read(selectedDateProvider)),
      (next, next),
    );

    // A date picked by hand stays, and coming back to the app on the same day
    // changes nothing.
    container.read(selectedDateProvider.notifier).select(day);
    await tester.pump(const Duration(days: 1));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(
      (container.read(todayProvider), container.read(selectedDateProvider)),
      (DateUtils.addDaysToDate(next, 1), day),
    );
    container.dispose();
  });
}
