import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:timezone/timezone.dart';

// Hands [notification] to Android, in place of an earlier one with the same id.
Future<void> scheduleNotification(AppNotification notification) =>
    FlutterLocalNotificationsPlugin().zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.toPayload(),
      // The exact moment is already worked out, so UTC is enough and no time zone data is needed.
      scheduledDate: TZDateTime.from(notification.time, UTC),
      notificationDetails: NotificationDetails(
        android: notification.channel.details(
          canMarkDone: notification.canMarkDone,
        ),
      ),
      // Android can hold other exact alarms back for some minutes while the phone sleeps, but never an alarm clock.
      androidScheduleMode: notification.channel == NotificationChannel.alarm
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.exactAllowWhileIdle,
    );
