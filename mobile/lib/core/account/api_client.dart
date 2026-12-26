import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/erase_blocked_account.dart';
import 'package:nudge/core/app_update/update_required_provider.dart';
import 'package:nudge/core/app_version.dart';
import 'package:nudge/core/http_client.dart';

// Every request to the API goes through this client. It says which app asks, and the first answer that says the account is blocked or the app is too old counts, whichever request it is.
final apiClientProvider = Provider<Client>(
  (providerRef) => _ApiClient(
    providerRef.watch(httpClientProvider),
    readVersion: () => providerRef.read(appVersionProvider.future),
    onOutdated: () => providerRef
        .read(isUpdateRequiredProvider.notifier)
        .setRequired(isRequired: true),
    onBlocked: (userId) => eraseBlockedAccount(providerRef, userId),
  ),
);

class _ApiClient extends BaseClient {
  _ApiClient(
    this._client, {
    required this.readVersion,
    required this.onOutdated,
    required this.onBlocked,
  });

  final Client _client;
  final Future<String> Function() readVersion;
  final void Function() onOutdated;
  final Future<void> Function(String userId) onBlocked;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    request.headers.addAll({
      'x-app-version': await readVersion(),
      'x-app-platform': 'android',
    });
    final streamed = await _client.send(request);
    if (streamed.statusCode == HttpStatus.upgradeRequired) onOutdated();
    if (streamed.statusCode != HttpStatus.forbidden) return streamed;
    // Reading the body uses up the stream, so it is given on as a new one.
    final response = await Response.fromStream(streamed);
    if (AuthFailure.of(response) == AuthFailure.blocked) {
      if (jsonDecode(response.body) case {'userId': final String userId}) {
        await onBlocked(userId);
      }
    }
    return StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}
