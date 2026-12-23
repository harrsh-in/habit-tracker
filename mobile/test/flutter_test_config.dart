import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';

import 'fake_firebase.dart';
import 'fake_phone.dart';

// Flutter runs this around every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    fakePhone = FakePhone();
    fakeFirebase = FakeFirebase();
    // The app keeps the switch in memory, so a yes in one test would stay for the next.
    await setCollecting(isOn: false);
  });
  await testMain();
}
