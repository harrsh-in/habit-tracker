import 'package:http/http.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/api_url.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/usage_data/collection.dart';

// For a request with a body.
const jsonHeader = {'content-type': 'application/json'};

// Sends a request to [path] of the API, and throws an [AuthFailure] when it does not work.
Future<Response> sendRequest(
  String path,
  Future<Response> Function(Uri url) request,
) async {
  final url = apiUrl.resolve(path);
  final sinceStart = Stopwatch()..start();
  int? status;
  AuthFailure? failure;
  try {
    final response = await request(url).timeout(requestTimeout);
    status = response.statusCode;
    if (status != 200) throw AuthFailure.of(response);
    return response;
  } on Exception catch (error) {
    throw failure = error is AuthFailure ? error : AuthFailure.offline;
  } finally {
    logLine('Request finished', {
      'path': url.path,
      'milliseconds': sinceStart.elapsedMilliseconds,
      'status': ?status,
      'reason': ?failure?.name,
    }, isProblem: status != 200);
  }
}
