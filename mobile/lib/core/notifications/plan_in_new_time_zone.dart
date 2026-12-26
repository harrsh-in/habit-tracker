import 'package:nudge/core/database.dart';
import 'package:nudge/core/notifications/sync_notifications.dart';
import 'package:nudge/core/start_background.dart';

// Android runs this for a new time zone, also when the app is closed (AndroidManifest.xml). Like `answerInBackground`, it needs the phone, so no test on the computer can run it.
// coverage:ignore-start
@pragma('vm:entry-point')
Future<void> planInNewTimeZone(Uri? _) async {
  await startBackground();
  final database = AppDatabase();
  try {
    await syncNotifications(database);
  } finally {
    await database.close();
  }
}
// coverage:ignore-end
