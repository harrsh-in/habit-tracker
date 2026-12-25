import 'package:http/http.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/limits.dart';

// For a request with a body.
const jsonHeader = {'content-type': 'application/json'};

// Sends a request to the API, and throws an [AuthFailure] when it does not work.
Future<Response> sendRequest(Future<Response> Function() request) async {
  final Response response;
  try {
    response = await request().timeout(requestTimeout);
  } on Exception {
    throw AuthFailure.offline;
  }
  if (response.statusCode != 200) throw AuthFailure.of(response);
  return response;
}
