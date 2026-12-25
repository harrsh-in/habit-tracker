import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/main.dart';

import 'fake_phone.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart' show sidewaysPhone, useLargeText;

void main() {
  Future<void> ring(WidgetTester tester, String title) async {
    final alarm = AppNotification(
      channel: NotificationChannel.alarm,
      day: testToday,
      time: DateTime(2026, 12, 22, 9),
      title: title,
      body: '',
      actionId: 'h',
    );
    await alarmMain([alarm.toPayload()]);
    await tester.pumpAndSettle();
  }

  testWidgets('it shows the alarm in the theme of the app', (tester) async {
    final lastRun = ProviderContainer();
    await lastRun.read(themeModeProvider.notifier).select(ThemeMode.dark);
    lastRun.dispose();
    await ring(tester, 'Read');

    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('its buttons press those of the notification, and back stops', (
    tester,
  ) async {
    await ring(tester, 'Read');
    await tester.tap(find.text('Snooze'));
    await tester.tap(find.text('Stop'));
    await tester.binding.handlePopRoute();

    expect(fakePhone.argumentsOf('press'), ['Snooze', 'Stop', 'Stop']);
  });

  testWidgets('a long name fits sideways, with room under Stop', (
    tester,
  ) async {
    useLargeText(tester, size: sidewaysPhone);
    await ring(tester, 'Read ' * 10);

    expect(
      tester.getBottomLeft(find.byType(FilledButton)).dy,
      lessThan(sidewaysPhone.height - 40),
    );
  });

  testWidgets('a long name fits, and only the circle snoozes', (tester) async {
    useLargeText(tester);
    await ring(tester, 'Read ' * 10);

    await tester.tapAt(const Offset(5, 320));
    expect(fakePhone.argumentsOf('press'), isEmpty);
    await tester.tap(find.text('10 minutes'));
    expect(fakePhone.argumentsOf('press'), ['Snooze']);
  });
}
