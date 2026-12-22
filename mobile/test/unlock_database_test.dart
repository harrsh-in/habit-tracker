import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/unlock_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('a new file is encrypted and opens only with its key', () {
    final directory = Directory.systemTemp.createTempSync();
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/test.sqlite';

    String read(String key) {
      final db = sqlite3.open(path);
      addTearDown(db.close);
      unlockDatabase(db, key);
      return db.select('SELECT v FROM t').single['v'] as String;
    }

    final db = sqlite3.open(path);
    unlockDatabase(db, 'key');
    db
      ..execute('CREATE TABLE t (v TEXT)')
      ..execute("INSERT INTO t VALUES ('kept')")
      ..close();

    expect(
      String.fromCharCodes(File(path).readAsBytesSync().take(15)),
      isNot('SQLite format 3'),
    );
    expect(read('key'), 'kept');
    expect(() => read('wrong'), throwsA(isA<SqliteException>()));
  });
}
