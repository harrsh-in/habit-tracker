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
      final database = sqlite3.open(path);
      addTearDown(database.close);
      unlockDatabase(database, key);
      return database.select('SELECT v FROM t').single['v'] as String;
    }

    final database = sqlite3.open(path);
    unlockDatabase(database, 'key');
    database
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
