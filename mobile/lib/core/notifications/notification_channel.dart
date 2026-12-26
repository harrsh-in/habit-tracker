import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/limits.dart';

// Names of the notification buttons, sent back when one is pressed.
const markDoneAction = 'done';
const snoozeAction = 'snooze';

// Texts also used on the alarm screen.
const snoozeLabel = 'Snooze';
const stopLabel = 'Stop';

const _snooze = AndroidNotificationAction(snoozeAction, snoozeLabel);

// Behind the app icon. Android takes one color for light and dark.
final _accent = AppColors.light.highlight;

// Android's own flag to repeat the sound until the notification is answered.
const _insistentFlag = 4;

// Each one has its own page in the Android settings. Android fixes the sound and importance when a channel is first made, so a later change here needs a new [id]. `notification` and `alarm` have the names of the `Reminder` values.
enum NotificationChannel {
  notification('notification_reminders', 'Notification Reminders'),
  alarm('alarm_reminders', 'Alarm Reminders'),
  overview('daily_overview', 'Daily Overview');

  const NotificationChannel(this.channelId, this.label);

  final String channelId;
  final String label;

  AndroidNotificationDetails details({bool canMarkDone = true}) =>
      switch (this) {
        notification => AndroidNotificationDetails(
          channelId,
          label,
          color: _accent,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: [
            if (canMarkDone)
              const AndroidNotificationAction(markDoneAction, 'Mark done'),
            _snooze,
          ],
        ),
        alarm => AndroidNotificationDetails(
          channelId,
          label,
          color: _accent,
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
          // A tap opens the alarm screen, and it goes on ringing until a button is pressed.
          autoCancel: false,
          // No Mark done: when it rings, the item is usually not done yet (user choice). Any button removes the notification, so Stop needs no code of its own.
          actions: const [
            _snooze,
            AndroidNotificationAction('stop', stopLabel),
          ],
        ),
        overview => AndroidNotificationDetails(
          channelId,
          label,
          color: _accent,
          // Empty, so the open notification shows every line of the body.
          styleInformation: const BigTextStyleInformation(''),
        ),
      };

  // For the plugin, which takes them wrapped.
  NotificationDetails notificationDetails({required bool canMarkDone}) =>
      NotificationDetails(android: details(canMarkDone: canMarkDone));

  AndroidNotificationChannel get androidChannel {
    final AndroidNotificationDetails(
      :importance,
      :sound,
      :audioAttributesUsage,
    ) = details();
    return AndroidNotificationChannel(
      channelId,
      label,
      importance: importance,
      sound: sound,
      audioAttributesUsage: audioAttributesUsage,
    );
  }
}
