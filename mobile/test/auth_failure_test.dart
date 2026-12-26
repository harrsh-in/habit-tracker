import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/play_integrity.dart';
import 'package:nudge/core/api_url.dart';

import 'fake_server.dart';

void main() {
  test('a build with no flag uses the real server', () {
    expect('$apiUrl', 'https://api-nudge.harrsh.com');
  });

  for (final (answer, failure) in [
    for (final failure in AuthFailure.values)
      if (failure.code case final code?) (refusal(code), failure),
    (refusal('INVALID_EMAIL_OR_PASSWORD', 401), AuthFailure.wrongLogin),
    (refusal('UNAUTHORIZED', 401), AuthFailure.loggedOut),
    (
      Response('{"message":"Too many requests."}', 429),
      AuthFailure.tooManyTries,
    ),
    (Response('<h1>Bad gateway</h1>', 502), AuthFailure.server),
  ]) {
    test('${answer.statusCode} ${answer.body} is ${failure.name}', () {
      expect(AuthFailure.of(answer), failure);
    });
  }

  test('a login answered without a token is a problem of the server', () {
    final server = FakeServer()
      ..answers['/sign-in/email'] = Response('{"user":{}}', 200);
    expect(
      AuthApi(
        server.client,
        const PlayIntegrity(0),
      ).logIn(email: testEmail, password: testPassword, check: 'passed'),
      throwsA(AuthFailure.server),
    );
  });

  // flutter_test answers every real request with 400.
  test('the app uses a real client', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(
      container
          .read(authApiProvider)
          .sendResetCode(email: testEmail, check: 'passed'),
      throwsA(AuthFailure.server),
    );
  });
}
