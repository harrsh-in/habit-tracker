import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/notifications/answer_notification.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/show_save_failed.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/core/write_in_background.dart';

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

Future<void> answerResponse(
  AppDatabase database,
  NotificationResponse response,
) => writeInBackground(database, () async {
  final notification = AppNotification.fromPayload(response.payload ?? '');
  try {
    await answerNotification(database, notification, response.actionId);
  } on Exception catch (error, stack) {
    reportError(error, stack);
    await showSaveFailed(notification);
  }
});
