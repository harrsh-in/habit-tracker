import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'fake_firebase.dart';
import 'fake_phone.dart';

// Flutter runs this around every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    fakePhone = FakePhone();
    fakeFirebase = FakeFirebase();
    PackageInfo.setMockInitialValues(
      appName: appName,
      packageName: 'com.harrsh.nudge',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    // The app keeps the switch in memory, so a yes in one test would stay for the next.
    await setCollecting(isOn: false);
  });
  await testMain();
}
