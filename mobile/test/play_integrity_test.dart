import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/account/play_integrity.dart';

import 'fake_server.dart';

const _channel = MethodChannel('nudge/integrity');

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  late FakeServer server;

  setUp(() {
    calls.clear();
    server = FakeServer()..answers['/sign-in/email'] = loggedInAnswer;
  });
  tearDown(
    () =>
        binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null),
  );

  void answer(String? Function() token) => binding.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async {
        calls.add(call);
        return token();
      });

  Future<String?> sentProof({int cloudProject = 7}) async {
    await AuthApi(
      server.client,
      PlayIntegrity(cloudProject),
    ).logIn(email: testEmail, password: testPassword, check: 'passed');
    return server.requests.single.headers['x-integrity-token'];
  }

  test('a login sends a proof for its path and body', () async {
    answer(() => 'proof');
    expect(await sentProof(), 'proof');
    final content = '/api/auth/sign-in/email\n${server.requests.single.body}';
    expect(calls.single.arguments, {
      'cloudProject': 7,
      'requestHash': '${sha256.convert(content.codeUnits)}',
    });
  });

  test('with no Google Cloud project nothing is asked', () async {
    answer(() => 'proof');
    expect(await sentProof(cloudProject: 0), isNull);
    expect(calls, isEmpty);
  });

  test('a login goes on when Google Play gives no proof', () async {
    answer(() => throw PlatformException(code: '-3'));
    expect(await sentProof(), isNull);
  });

  test('a request of a logged-in user needs no proof', () async {
    answer(() => 'proof');
    await AuthApi(server.client, const PlayIntegrity(7)).logOut(testAccount);
    expect(calls, isEmpty);
  });
}
