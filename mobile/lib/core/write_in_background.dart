import 'dart:ui';

import 'package:nudge/core/database.dart';
import 'package:nudge/core/notifications/sync_notifications.dart';

// Where the open app listens for a change made here.
const databaseChangedPort = 'database_changed';

// For a tap on a notification, outside the app: runs [write], brings the notifications in step and closes [database]. Then it tells the open app, if any, to read again.
Future<void> writeInBackground(
  AppDatabase database,
  Future<void> Function() write,
) async {
  try {
    await write();
    await syncNotifications(database);
  } finally {
    await database.close();
    // Also after a failure: the write can be saved although the plan is not.
    IsolateNameServer.lookupPortByName(databaseChangedPort)?.send(null);
  }
}
