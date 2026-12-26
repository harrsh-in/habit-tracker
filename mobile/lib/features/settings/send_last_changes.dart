import 'package:nudge/core/database.dart';
import 'package:nudge/core/sync/phone_data.dart';

// Sends what is left before a logout. False when some of it could not be sent.
Future<bool> sendLastChanges(
  AppDatabase database,
  Future<void> Function() sync,
) async {
  if (!await hasUnsent(database)) return true;
  await sync();
  return !await hasUnsent(database);
}
