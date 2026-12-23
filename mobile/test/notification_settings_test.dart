import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/notifications/overview_time.dart';
import 'package:habit_tracker/core/notifications/snooze_minutes.dart';
import 'package:habit_tracker/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_phone.dart';
import 'pump_today.dart' show tapAndSettle;

Future<void> _pumpSettings(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(home: Scaffold(body: SettingsScreen())),
    ),
  );
  await tester.pumpAndSettle();
}

List<bool> _toggles(WidgetTester tester) => [
  for (final toggle in tester.widgetList<Switch>(find.byType(Switch)))
    toggle.value,
];

void main() {
  testWidgets('without permission the toggles are off and a tap asks again', (
    tester,
  ) async {
    fakePhone
      ..isAllowed = false
      ..refusals = 1;
    await _pumpSettings(tester);
    expect(_toggles(tester), [false, false]);

    await tapAndSettle(tester, find.byType(Switch).first);
    expect(_toggles(tester), [true, true]);
    expect(fakePhone.argumentsOf('openChannelSettings'), isEmpty);
    expect(fakePhone.argumentsOf('openAppNotificationSettings'), isEmpty);
  });

  testWidgets('after two refusals a tap opens the Android settings', (
    tester,
  ) async {
    fakePhone
      ..isAllowed = false
      ..allowsWhenAsked = false
      ..refusals = 1;
    await _pumpSettings(tester);

    // The second refusal, given just now, is respected.
    await tapAndSettle(tester, find.text('Alarm Reminders'));
    expect(fakePhone.argumentsOf('openAppNotificationSettings'), isEmpty);
    await tapAndSettle(tester, find.text('Alarm Reminders'));
    expect(fakePhone.argumentsOf('openAppNotificationSettings'), hasLength(1));

    // Allowed there, then back in the app.
    fakePhone.isAllowed = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(_toggles(tester), [true, true]);
  });

  testWidgets('a type turned off in Android is off and opens its page', (
    tester,
  ) async {
    fakePhone.blockedChannel = 'alarm_reminders';
    await _pumpSettings(tester);
    expect(_toggles(tester), [true, false]);

    await tapAndSettle(tester, find.byType(Switch).last);
    expect(fakePhone.argumentsOf('openChannelSettings'), ['alarm_reminders']);
  });

  testWidgets('each reminder type opens its Android page', (tester) async {
    await _pumpSettings(tester);
    await tapAndSettle(tester, find.text('Notification Reminders'));
    await tapAndSettle(tester, find.text('Alarm Reminders'));

    expect(fakePhone.argumentsOf('openChannelSettings'), [
      'notification_reminders',
      'alarm_reminders',
    ]);
  });

  testWidgets('the snooze length is kept', (tester) async {
    await _pumpSettings(tester);
    expect(find.text('10 minutes'), findsOneWidget);

    await tapAndSettle(tester, find.text('Snooze'));
    await tapAndSettle(tester, find.text('30 minutes'));
    expect(find.text('30 minutes'), findsOneWidget);
    expect(await readSnoozeMinutes(), 30);
  });

  testWidgets('the overview is at 9:00 until it is turned off', (tester) async {
    await _pumpSettings(tester);
    expect(find.text('9:00 AM'), findsOneWidget);

    await tapAndSettle(tester, find.byIcon(Icons.close));
    expect(find.text('Not set'), findsOneWidget);
    expect(await readOverviewTime(), isNull);

    await tapAndSettle(tester, find.text('Daily Overview'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(await readOverviewTime(), isNull);

    await tapAndSettle(tester, find.text('Daily Overview'));
    await tapAndSettle(tester, find.text('OK'));
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(await readOverviewTime(), defaultOverviewTime);
    expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);
  });
}
