import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/now_provider.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/features/today/selected_date.dart';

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

    // A date picked by hand stays, and coming back to the app on the same day changes nothing.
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

  // When summer time ends, one hour comes twice, and a time made from its hour and minute can be an hour off. A clock in UTC is off in the same way on a computer in any other time zone.
  test(
    'the minute is read once, also when a local time would be off',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var reads = 0;
      final counted = Clock(() {
        reads++;
        return DateTime.utc(2026, 11, 1, 6, 30, 20);
      });
      await withClock(counted, () async {
        container.listen(nowProvider, (_, _) {});
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      expect(reads, 1);
      expect(container.read(nowProvider), DateTime.utc(2026, 11, 1, 6, 30));
    },
  );
}
