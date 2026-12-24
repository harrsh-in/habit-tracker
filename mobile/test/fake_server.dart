import 'dart:convert';

import 'package:http/http.dart';
import 'package:http/testing.dart';

const testName = 'Asha';
const testEmail = 'asha@example.com';
const testPassword = 'First-password-1';
const testToken = 'signed.token';
const testBearer = 'Bearer $testToken';

// The answer to a login or a verified email.
final loggedInAnswer = Response(
  jsonEncode({
    'user': {'name': testName, 'email': testEmail},
  }),
  200,
  headers: {'set-auth-token': testToken},
);

Response refusal(String code, [int status = 400]) =>
    Response(jsonEncode({'code': code}), status);

// Stands in for the account paths of the API.
class FakeServer {
  final requests = <Request>[];
  // The answer of each path, without `/api/auth`. Any other path works and says nothing.
  final answers = <String, Response>{};
  // Holds every answer back until it is done.
  Future<void> delay = Future.value();
  bool isReachable = true;
  // Whether the new password is a leaked one, which the user has to accept.
  bool refusesLeaked = false;

  late final client = MockClient((request) async {
    requests.add(request);
    await delay;
    if (!isReachable) throw ClientException('No route to host');
    if (refusesLeaked && !_acceptsLeak(request)) {
      return refusal('PASSWORD_COMPROMISED');
    }
    return answers[_pathOf(request)] ?? Response('{}', 200);
  });

  // Path and body of each request.
  List<String> get log => [
    for (final request in requests) '${_pathOf(request)} ${request.body}',
  ];

  bool _acceptsLeak(Request request) =>
      request.headers['x-accept-leaked-password'] == 'true';

  String _pathOf(Request request) =>
      request.url.path.replaceFirst('/api/auth', '');
}
