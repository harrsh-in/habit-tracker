import 'package:nudge/core/database.dart';
import 'package:nudge/core/start_background.dart';
import 'package:nudge/core/write_in_background.dart';

// Android runs this for a new time zone, also when the app is closed (AndroidManifest.xml). Like `answerInBackground`, it needs the phone, so no test on the computer can run it.
// coverage:ignore-start
@pragma('vm:entry-point')
Future<void> planInNewTimeZone(Uri? _) async {
  await startBackground();
  // Nothing to write. It plans again, and tells the open app of new locks.
  await writeInBackground(AppDatabase(), () async {});
}
// coverage:ignore-end
