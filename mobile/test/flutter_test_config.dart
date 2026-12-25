import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/app_name.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'fake_phone.dart';

// Flutter runs this around every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    fakePhone = FakePhone();
    PackageInfo.setMockInitialValues(
      appName: appName,
      packageName: 'com.harrsh.nudge',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });
  await testMain();
}
