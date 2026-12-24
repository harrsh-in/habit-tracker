import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/notifications/sync_notifications.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';

// Android runs this for a new time zone, also when the app is closed (AndroidManifest.xml). Like `answerInBackground`, it needs the phone, so no test on the computer can run it.
// coverage:ignore-start
@pragma('vm:entry-point')
Future<void> planInNewTimeZone(Uri? _) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await startUsageData(await readConsent());
  final database = AppDatabase();
  try {
    await syncNotifications(database);
  } finally {
    await database.close();
  }
}
// coverage:ignore-end
