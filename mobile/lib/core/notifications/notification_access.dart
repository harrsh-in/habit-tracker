import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/notifications/android_notifications.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _askedKey = 'asked_notification_permission';

// What Android lets the app show: [isAllowed] for the whole app, [blockedIds] for channels turned off one by one.
typedef NotificationAccess = ({bool isAllowed, Set<String> blockedIds});

// Read again when the app comes back to the front, as the user can change it in the Android settings.
final notificationAccessProvider = FutureProvider<NotificationAccess>((
  providerRef,
) async {
  final lifecycle = AppLifecycleListener(onResume: providerRef.invalidateSelf);
  providerRef.onDispose(lifecycle.dispose);
  final channels = await androidNotifications?.getNotificationChannels();
  return (
    isAllowed: await androidNotifications?.areNotificationsEnabled() ?? false,
    blockedIds: {
      for (final channel in channels ?? const <AndroidNotificationChannel>[])
        if (channel.importance == Importance.none) channel.id,
    },
  );
});

// Asks when the app is opened for the first time (user choice). Only once: Android stops showing its question after two refusals.
Future<void> askOnFirstOpen() async {
  final preferences = SharedPreferencesAsync();
  if (await preferences.getBool(_askedKey) ?? false) return;
  await androidNotifications?.requestNotificationsPermission();
  await preferences.setBool(_askedKey, true);
}

// Asks again after a refusal. When Android no longer shows its question, its settings page is the only way left. [canAskAgain] is true only between the first and the second refusal, so false both before and after means there was no question.
Future<void> askAgain() async {
  final couldAsk = await canAskAgain();
  final isAllowed =
      await androidNotifications?.requestNotificationsPermission() ?? false;
  logEvent(UsageEvent.notificationPermissionAnswered, {
    'is_allowed': isAllowed,
  });
  if (!isAllowed && !couldAsk && !await canAskAgain()) {
    await androidNotifications?.openAppNotificationSettings();
  }
}
