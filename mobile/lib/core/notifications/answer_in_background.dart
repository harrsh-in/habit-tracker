import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/notifications/answer_notification.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/show_save_failed.dart';
import 'package:habit_tracker/core/notifications/sync_notifications.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/core/usage_data/start_usage_data.dart';

// Where the open app listens for a change made here.
const databaseChangedPort = 'database_changed';

// Android runs this for a notification button, apart from the app and even when the app is closed. So it opens the database on its own. It needs the phone's plugins and Keystore, so no test on the computer can run it.
// coverage:ignore-start
@pragma('vm:entry-point')
Future<void> answerInBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await startUsageData(await readConsent());
  await answerResponse(AppDatabase(), response);
}
// coverage:ignore-end

// Answers with [database] and closes it, then tells the open app, if any, to read again.
Future<void> answerResponse(
  AppDatabase database,
  NotificationResponse response,
) async {
  try {
    final notification = AppNotification.fromPayload(response.payload ?? '');
    try {
      await answerNotification(database, notification, response.actionId);
    } on Exception catch (error, stack) {
      reportError(error, stack);
      await showSaveFailed(notification);
    }
    await syncNotifications(database);
  } finally {
    await database.close();
  }
  IsolateNameServer.lookupPortByName(databaseChangedPort)?.send(null);
}
