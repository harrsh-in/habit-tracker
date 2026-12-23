import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/notifications/android_notifications.dart';
import 'package:habit_tracker/core/notifications/answer_in_background.dart';
import 'package:habit_tracker/core/notifications/answer_notification.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_access.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/notifications/notification_sync_provider.dart';
import 'package:habit_tracker/core/notifications/phone.dart';
import 'package:habit_tracker/core/router.dart';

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

// Alarm screens not answered yet. Two alarms can ring at the same time.
var _openAlarms = 0;

// An alarm opens its own screen. Any other notification only opens the app.
Future<void> _open(
  ProviderContainer container,
  NotificationResponse response,
) async {
  final notification = AppNotification.fromPayload(response.payload ?? '');
  if (notification.channel != NotificationChannel.alarm) return;
  _openAlarms++;
  final answer = await container
      .read(routerProvider)
      .push<String>('/alarm', extra: notification);
  _openAlarms--;
  // With another alarm below, the app stays over the lock screen for it.
  if (_openAlarms == 0) await closeAlarm();
  // It rings until it is removed. A snooze takes the same id, so this comes first.
  await FlutterLocalNotificationsPlugin().cancel(id: notification.id);
  await answerNotification(
    container.read(databaseProvider),
    notification,
    answer,
  );
}
