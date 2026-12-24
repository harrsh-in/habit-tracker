import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/notifications/overview_time.dart';
import 'package:nudge/core/notifications/snooze_minutes.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/features/settings/channel_row.dart';
import 'package:nudge/features/settings/settings_screen.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'fake_phone.dart';
import 'pump_today.dart' show tapAndSettle, useTallScreen;

// Reads as empty, and refuses every write.
base class _BrokenPreferences extends InMemorySharedPreferencesAsync {
  _BrokenPreferences() : super.empty();

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) => throw PlatformException(code: 'refused');

  @override
  Future<bool> setStringList(
    String key,
    List<String> value,
    SharedPreferencesOptions options,
  ) => throw PlatformException(code: 'refused');

  @override
  Future<bool> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) => throw PlatformException(code: 'refused');

  @override
  Future<bool> setInt(
    String key,
    int value,
    SharedPreferencesOptions options,
  ) => throw PlatformException(code: 'refused');
}

Future<void> _pumpSettings(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(home: Scaffold(body: SettingsScreen())),
    ),
  );
  await tester.pumpAndSettle();
}

final _channelSwitches = find.descendant(
  of: find.byType(ChannelRow),
  matching: find.byType(Switch),
);

List<bool> _toggles(WidgetTester tester) => [
  for (final toggle in tester.widgetList<Switch>(_channelSwitches))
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

    await tapAndSettle(tester, _channelSwitches.first);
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

    await tapAndSettle(tester, _channelSwitches.last);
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

  testWidgets('a setting that cannot be saved says so and stays as it was', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance = _BrokenPreferences();
    useTallScreen(tester);
    await _pumpSettings(tester);

    for (final choose in [
      () => tapAndSettle(tester, find.text('Haptic feedback')),
      () => tapAndSettle(tester, find.text('Dark')),
      () => tapAndSettle(tester, find.byIcon(Icons.close)),
      () async {
        await tapAndSettle(tester, find.text('Snooze'));
        await tapAndSettle(tester, find.text('30 minutes'));
      },
      () => tapAndSettle(tester, find.text(usageDataLabel)),
    ]) {
      await choose();
      expect(find.text(saveFailedMessage), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(SettingsScreen)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('10 minutes'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isFalse);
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
