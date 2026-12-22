import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database_key.dart';

void main() {
  test('the key is made once, as 64 hex characters, then kept', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final key = await databaseKey();
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(await databaseKey(), key);
  });
}
