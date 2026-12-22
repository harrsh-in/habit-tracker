import 'package:sqlite3/common.dart';

// Opens [db] with [key]. A new file is encrypted with it from the start.
void unlockDatabase(CommonDatabase db, String key) {
  db.execute("PRAGMA key = '$key'");
  // Plain SQLite ignores PRAGMA key, so make sure the cipher build is loaded.
  if (db.select('PRAGMA cipher').isEmpty) throw StateError('No cipher');
}
