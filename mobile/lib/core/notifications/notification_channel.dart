import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_tracker/core/limits.dart';

// Names of the notification buttons, sent back when one is pressed.
const markDoneAction = 'done';
const snoozeAction = 'snooze';

// Their texts, also used on the alarm screen.
const markDoneLabel = 'Mark done';
const snoozeLabel = 'Snooze';

const _markDone = AndroidNotificationAction(markDoneAction, markDoneLabel);

// Android's own flag to repeat the sound until the notification is answered.
const _insistentFlag = 4;

// Each one has its own page in the Android settings. Android fixes the sound and importance when a channel is first made, so a later change here needs a new [id]. `notification` and `alarm` have the names of the `Reminder` values.
enum NotificationChannel {
  notification('notification_reminders', 'Notification Reminders'),
  alarm('alarm_reminders', 'Alarm Reminders'),
  overview('daily_overview', 'Daily Overview');

  const NotificationChannel(this.id, this.label);

  final String id;
  final String label;

  AndroidNotificationDetails details({bool canMarkDone = true}) =>
      switch (this) {
        notification => AndroidNotificationDetails(
          id,
          label,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: [if (canMarkDone) _markDone],
        ),
        alarm => AndroidNotificationDetails(
          id,
          label,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          sound: const UriAndroidNotificationSound(
            'content://settings/system/alarm_alert',
          ),
          audioAttributesUsage: AudioAttributesUsage.alarm,
          additionalFlags: Int32List.fromList([_insistentFlag]),
          timeoutAfter: alarmTimeout.inMilliseconds,
          fullScreenIntent: true,
          actions: [
            const AndroidNotificationAction(snoozeAction, snoozeLabel),
            if (canMarkDone) _markDone,
          ],
        ),
        overview => AndroidNotificationDetails(
          id,
          label,
          // Empty, so the open notification shows every line of the body.
          styleInformation: const BigTextStyleInformation(''),
        ),
      };

  AndroidNotificationChannel get androidChannel {
    final AndroidNotificationDetails(
      :importance,
      :sound,
      :audioAttributesUsage,
    ) = details();
    return AndroidNotificationChannel(
      id,
      label,
      importance: importance,
      sound: sound,
      audioAttributesUsage: audioAttributesUsage,
    );
  }
}
