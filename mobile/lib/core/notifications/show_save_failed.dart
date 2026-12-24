import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/save_or_tell.dart';

// Says that the button of [notification] was not saved (user choice). It takes the same place and payload, so "Mark done" and a tap work again. Always the quiet channel: an alarm must not ring again for this.
Future<void> showSaveFailed(AppNotification notification) =>
    FlutterLocalNotificationsPlugin().show(
      id: notification.notificationId,
      title: saveFailedMessage,
      body: notification.title,
      payload: notification.toPayload(),
      notificationDetails: NotificationDetails(
        android: NotificationChannel.notification.details(
          canMarkDone: notification.canMarkDone,
        ),
      ),
    );
