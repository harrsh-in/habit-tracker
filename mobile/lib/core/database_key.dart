import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage();
const _name = 'database_key';

// The key of the database file: 32 random bytes as hex, made on first launch and kept in the Android Keystore. Hex only, so it is safe inside a PRAGMA.
Future<String> databaseKey() async {
  final saved = await _storage.read(key: _name);
  if (saved != null) return saved;
  final random = Random.secure();
  final key = [
    for (var byteIndex = 0; byteIndex < 32; byteIndex++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
  await _storage.write(key: _name, value: key);
  return key;
}
