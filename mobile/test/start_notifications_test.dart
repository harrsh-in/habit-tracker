import 'dart:async';
import 'dart:ui' show IsolateNameServer;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/overview_time.dart';
import 'package:nudge/core/notifications/start_notifications.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/write_in_background.dart';
import 'package:nudge/features/alarm/alarm_screen.dart';
import 'package:nudge/main.dart';

import 'close_database.dart';
import 'fake_phone.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart' show loadDatabase, tapAndLoad;

final _alarm = AppNotification(
  channel: NotificationChannel.alarm,
  day: testToday,
  time: DateTime(2026, 12, 22, 9),
  title: 'Read',
  body: 'Health',
  actionId: 'h',
);

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(() => closeDatabase(tester, database));
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    // Off, so only what a test does is planned.
    await container.read(overviewTimeProvider.notifier).choose(null);
    await tester.runAsync(
      () => database.into(database.actions).insert(habitItem()),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NudgeApp()),
    );
    unawaited(startNotifications(container));
    await loadDatabase(tester);
  }

  testWidgets('it makes a page in the Android settings per channel', (
    tester,
  ) async {
    await start(tester);

    expect(
      [
        for (final channel in fakePhone.argumentsOf(
          'createNotificationChannel',
        ))
          (channel! as Map<Object?, Object?>)['name'],
      ],
      ['Notification Reminders', 'Alarm Reminders', 'Daily Overview'],
    );
    expect(find.byType(AlarmScreen), findsNothing);
  });

  testWidgets('it asks for the permission on the first open only', (
    tester,
  ) async {
    await start(tester);
    expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);

    await startNotifications(container);
    expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);
  });

  testWidgets('an alarm that opens the app stops and stays pending', (
    tester,
  ) async {
    fakePhone
      ..launch = _alarm
      ..shown[_alarm.notificationId] = NotificationChannel.alarm.channelId;
    await start(tester);
    expect(find.byType(AlarmScreen), findsOneWidget);

    await tapAndLoad(tester, find.text('Stop'));
    expect(find.byType(AlarmScreen), findsNothing);
    expect(fakePhone.argumentsOf('closeAlarm'), hasLength(1));
    expect(fakePhone.shown, isEmpty);
    final entries = await tester.runAsync(
      () => database.select(database.entries).get(),
    );
    expect(entries, isEmpty);
  });

  testWidgets('an alarm that cannot be snoozed says so', (tester) async {
    await start(tester);
    fakePhone.canPlan = false;
    unawaited(fakePhone.tap(_alarm));
    await loadDatabase(tester);

    await tapAndLoad(tester, find.text('Snooze'));
    expect(find.text(saveFailedMessage), findsOneWidget);
  });

  testWidgets('an alarm while the app is open can be snoozed or stopped', (
    tester,
  ) async {
    await start(tester);

    for (final (button, snoozes) in [('Snooze', 1), ('Stop', 1)]) {
      unawaited(fakePhone.tap(_alarm));
      await loadDatabase(tester);
      await tapAndLoad(tester, find.text(button));
      expect(find.byType(AlarmScreen), findsNothing, reason: button);
      expect(
        fakePhone.argumentsOf('zonedSchedule'),
        hasLength(snoozes),
        reason: button,
      );
    }
  });

  testWidgets('an alarm with a long name fits, and only its circle snoozes', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await start(tester);
    unawaited(
      fakePhone.tap(
        AppNotification(
          channel: NotificationChannel.alarm,
          day: testToday,
          time: _alarm.time,
          title: 'Read ' * 10,
          body: '',
          actionId: 'h',
        ),
      ),
    );
    await loadDatabase(tester);

    await tester.tapAt(const Offset(5, 320));
    await loadDatabase(tester);
    expect(find.byType(AlarmScreen), findsOneWidget);

    await tapAndLoad(tester, find.text('10 minutes'));
    expect(find.byType(AlarmScreen), findsNothing);
    expect(fakePhone.argumentsOf('zonedSchedule'), hasLength(1));
  });

  testWidgets('each alarm opens once, and the last answer leaves the lock', (
    tester,
  ) async {
    await start(tester);
    final otherAlarm = AppNotification(
      channel: NotificationChannel.alarm,
      day: testToday,
      time: _alarm.time,
      title: 'Run',
      body: '',
      actionId: 'other',
    );
    // Android keeps the notification on screen, so it can be tapped again.
    for (final alarm in [_alarm, _alarm, otherAlarm]) {
      unawaited(fakePhone.tap(alarm));
      await loadDatabase(tester);
    }

    for (final closed in [0, 1]) {
      await tapAndLoad(tester, find.text('Stop'));
      expect(fakePhone.argumentsOf('closeAlarm'), hasLength(closed));
    }
    expect(find.byType(AlarmScreen), findsNothing);
  });

  testWidgets('a tap on another notification only opens the app', (
    tester,
  ) async {
    await start(tester);
    unawaited(
      fakePhone.tap(
        AppNotification(
          channel: NotificationChannel.notification,
          day: testToday,
          time: _alarm.time,
          title: 'Read',
          body: 'Health',
          actionId: 'h',
        ),
      ),
    );
    await loadDatabase(tester);

    expect(find.byType(AlarmScreen), findsNothing);
  });

  testWidgets('a broken alarm from another app leaves the lock screen', (
    tester,
  ) async {
    await start(tester);
    unawaited(fakePhone.open(1, '{"channel":"alarm"}'));
    await loadDatabase(tester);

    expect(find.byType(AlarmScreen), findsNothing);
    expect(fakePhone.argumentsOf('closeAlarm'), hasLength(1));
  });

  testWidgets('quick changes share one waiting sync', (tester) async {
    await start(tester);
    fakePhone.calls.clear();
    for (var changes = 0; changes < 5; changes++) {
      database.markTablesUpdated(database.allTables);
    }
    await loadDatabase(tester);
    // The one that runs and the one that waits for it.
    expect(
      fakePhone.argumentsOf('pendingNotificationRequests').length,
      inInclusiveRange(1, 2),
    );
  });

  testWidgets('the overview time and a change from outside plan again', (
    tester,
  ) async {
    await start(tester);
    expect(fakePhone.planned, isEmpty);

    await container
        .read(overviewTimeProvider.notifier)
        .choose(const TimeOfDay(hour: 7, minute: 0));
    await loadDatabase(tester);
    expect(fakePhone.planned.length, inInclusiveRange(plannedDays - 1, 30));

    fakePhone.calls.clear();
    IsolateNameServer.lookupPortByName(databaseChangedPort)?.send(null);
    await loadDatabase(tester);
    expect(fakePhone.argumentsOf('pendingNotificationRequests'), isNotEmpty);
  });
}
