import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/unlock_database.dart';
import 'package:sqlite3/sqlite3.dart';

const _key = 'test-key';

void main() {
  late String path;

  setUp(() {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    path = '${dir.path}/test.sqlite';
  });

  // Writes one row, then reads the file back with [unlock] (or none).
  void write({required bool unlock}) {
    final db = sqlite3.open(path);
    if (unlock) unlockDatabase(db, _key);
    db
      ..execute('CREATE TABLE t (v TEXT)')
      ..execute("INSERT INTO t VALUES ('kept')")
      ..close();
  }

  String read({String key = _key}) {
    final db = sqlite3.open(path);
    addTearDown(db.close);
    unlockDatabase(db, key);
    return db.select('SELECT v FROM t').single['v'] as String;
  }

  bool isPlain() =>
      String.fromCharCodes(File(path).readAsBytesSync().take(15))
          .startsWith('SQLite format 3');

  test('a new file is encrypted and opens only with its key', () {
    write(unlock: true);
    expect(isPlain(), isFalse);
    expect(read(), 'kept');
    expect(() => read(key: 'wrong'), throwsA(isA<SqliteException>()));
  });

  test('a plain file from before encryption is encrypted with its data', () {
    write(unlock: false);
    expect(isPlain(), isTrue);
    expect(read(), 'kept');
    expect(isPlain(), isFalse);
    expect(read(), 'kept');
  });
}
