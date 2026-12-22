import 'dart:io';

import 'package:sqlite3/common.dart';

// The first bytes of every SQLite file that is not encrypted.
const _plainHeader = 'SQLite format 3\x00';

// Opens [db] with [key]. A plain file, left by a version from before
// encryption, is encrypted in place first, so its data is kept.
void unlockDatabase(CommonDatabase db, String key) {
  final path = db.select('PRAGMA database_list').first['file'] as String;
  db.execute("PRAGMA ${_isPlain(path) ? 'rekey' : 'key'} = '$key'");
  // Plain SQLite ignores PRAGMA key, so make sure the cipher build is loaded.
  if (db.select('PRAGMA cipher').isEmpty) throw StateError('No cipher');
}

bool _isPlain(String path) {
  final file = File(path);
  if (!file.existsSync()) return false;
  final head = file.openSync();
  try {
    return String.fromCharCodes(head.readSync(_plainHeader.length)) ==
        _plainHeader;
  } finally {
    head.closeSync();
  }
}
