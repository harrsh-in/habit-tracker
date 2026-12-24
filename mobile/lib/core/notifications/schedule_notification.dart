import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nudge/core/notifications/android_notifications.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:timezone/timezone.dart';

// False only on Android 12, when the user turned "Alarms & reminders" off for the app. The plugin then refuses every exact time.
Future<bool> canPlanExact() async =>
    await androidNotifications?.canScheduleExactNotifications() ?? true;

// Hands [notification] to Android, in place of an earlier one with the same id.
Future<void> scheduleNotification(AppNotification notification) async =>
    FlutterLocalNotificationsPlugin().zonedSchedule(
      id: notification.notificationId,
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
      androidScheduleMode: !await canPlanExact()
          // Some minutes late is better than no reminder.
          ? AndroidScheduleMode.inexactAllowWhileIdle
          // Android can hold other exact alarms back for some minutes while the phone sleeps, but never an alarm clock.
          : notification.channel == NotificationChannel.alarm
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.exactAllowWhileIdle,
    );
