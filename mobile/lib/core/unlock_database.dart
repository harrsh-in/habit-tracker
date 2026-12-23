import 'package:sqlite3/common.dart';

// Opens [database] with [key]. A new file is encrypted with it from the start.
void unlockDatabase(CommonDatabase database, String key) {
  database.execute("PRAGMA key = '$key'");
  // Plain SQLite ignores PRAGMA key, so make sure the cipher build is loaded.
  if (database.select('PRAGMA cipher').isEmpty) throw StateError('No cipher');
  // A notification button opens the file a second time, so wait for the other write instead of failing.
  database.execute('PRAGMA busy_timeout = 5000');
}
