import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/notifications/android_notifications.dart';
import 'package:nudge/core/notifications/answer_in_background.dart';
import 'package:nudge/core/notifications/answer_notification.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_access.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/notification_sync_provider.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/save_or_tell.dart';

// Called after `runApp`, so it does not slow the launch down.
Future<void> startNotifications(ProviderContainer container) async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
    onDidReceiveNotificationResponse: (response) =>
        unawaited(_open(container, response)),
    onDidReceiveBackgroundNotificationResponse: answerInBackground,
  );
  // Made now, so their Android pages open before the first reminder.
  for (final channel in NotificationChannel.values) {
    await androidNotifications?.createNotificationChannel(
      channel.androidChannel,
    );
  }
  container.listen(notificationSyncProvider, (_, _) {});

  final launch = await plugin.getNotificationAppLaunchDetails();
  if (launch?.notificationResponse case final response?) {
    // The router can open a screen only once the first one is there.
    await WidgetsBinding.instance.endOfFrame;
    await _open(container, response);
  }
  await askOnFirstOpen();
}

// The ids of the alarm screens not answered yet. Two alarms can ring at the same time.
final _openAlarms = <int>{};

// An alarm opens its own screen. Any other notification only opens the app.
Future<void> _open(
  ProviderContainer container,
  NotificationResponse response,
) async {
  final AppNotification notification;
  try {
    notification = AppNotification.fromPayload(response.payload ?? '');
  } on Object {
    // Another app can start this one with any text. MainActivity.kt may have taken it for an alarm, so go back behind the lock screen.
    if (_openAlarms.isEmpty) await closeAlarm();
    return;
  }
  if (notification.channel != NotificationChannel.alarm) return;
  final alarmId = notification.notificationId;
  // Its notification stays on screen while it rings, so a second tap must not open a second screen.
  if (!_openAlarms.add(alarmId)) return;
  final router = container.read(routerProvider);
  final answer = await router.pushNamed<String>(
    AppRoute.alarm.name,
    extra: notification,
  );
  _openAlarms.remove(alarmId);
  // With another alarm below, the app stays over the lock screen for it.
  if (_openAlarms.isEmpty) await closeAlarm();
  // It rings until it is removed. A snooze takes the same id, so this comes first.
  await FlutterLocalNotificationsPlugin().cancel(id: alarmId);
  Future<void> save() => answerNotification(
    container.read(databaseProvider),
    notification,
    answer,
  );
  final context = router.routerDelegate.navigatorKey.currentContext;
  if (context == null || !context.mounted) return save();
  await saveOrTell(ScaffoldMessenger.of(context), save);
}
