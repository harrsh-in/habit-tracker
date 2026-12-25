import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/notifications/android_notifications.dart';
import 'package:nudge/core/notifications/answer_in_background.dart';
import 'package:nudge/core/notifications/notification_access.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/notification_sync_provider.dart';

// Called after `runApp`, so it does not slow the launch down.
Future<void> startNotifications(ProviderContainer container) async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
    onDidReceiveBackgroundNotificationResponse: answerInBackground,
  );
  // Made now, so their Android pages open before the first reminder.
  for (final channel in NotificationChannel.values) {
    await androidNotifications?.createNotificationChannel(
      channel.androidChannel,
    );
  }
  container.listen(notificationSyncProvider, (_, _) {});

  await askOnFirstOpen();
}
