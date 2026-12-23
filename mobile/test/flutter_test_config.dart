import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fake_phone.dart';

// Flutter runs this around every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => fakePhone = FakePhone());
  await testMain();
}
