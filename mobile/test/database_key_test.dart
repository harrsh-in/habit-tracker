import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Runs first, as the mock values of the next test replace the real channel for good.
  test('a storage error never erases the key', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            calls.add(call);
            throw PlatformException(code: 'Keystore');
          },
        );

    await expectLater(databaseKey(), throwsA(isA<PlatformException>()));
    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(arguments['options'], containsPair('resetOnError', 'false'));
  });

  test('the key is made once, as 64 hex characters, then kept', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final key = await databaseKey();
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(await databaseKey(), key);
  });
}
