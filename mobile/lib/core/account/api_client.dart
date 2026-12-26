import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/erase_blocked_account.dart';
import 'package:nudge/core/http_client.dart';

// Every request to the API goes through this client, so the first answer that says an account is blocked erases it, whichever request it is.
final apiClientProvider = Provider<Client>(
  (providerRef) => _ApiClient(
    providerRef.watch(httpClientProvider),
    (userId) => eraseBlockedAccount(providerRef, userId),
  ),
);

class _ApiClient extends BaseClient {
  _ApiClient(this._client, this._onBlocked);

  final Client _client;
  final Future<void> Function(String userId) _onBlocked;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final streamed = await _client.send(request);
    if (streamed.statusCode != 403) return streamed;
    // Reading the body uses up the stream, so it is given on as a new one.
    final response = await Response.fromStream(streamed);
    if (AuthFailure.of(response) == AuthFailure.blocked) {
      if (jsonDecode(response.body) case {'userId': final String userId}) {
        await _onBlocked(userId);
      }
    }
    return StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}
