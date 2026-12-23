import 'dart:ui';

import 'package:nudge/core/database.dart';
import 'package:nudge/core/sync_phone.dart';

// Where the open app listens for a change made here.
const databaseChangedPort = 'database_changed';

// For a tap outside the app, on a notification or the home screen widget: runs [write], brings the phone in step and closes [database]. Then it tells the open app, if any, to read again.
Future<void> writeInBackground(
  AppDatabase database,
  Future<void> Function() write,
) async {
  try {
    await write();
    await syncPhone(database);
  } finally {
    await database.close();
  }
  IsolateNameServer.lookupPortByName(databaseChangedPort)?.send(null);
}
