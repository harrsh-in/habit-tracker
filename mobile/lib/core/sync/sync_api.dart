import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/send_request.dart';
import 'package:nudge/core/api_url.dart';
import 'package:nudge/core/http_client.dart';
import 'package:nudge/core/sync/sync_rows.dart';

typedef SyncPage = ({int change, bool hasMore, SyncRows rows});

final syncApiProvider = Provider(
  (providerRef) => SyncApi(providerRef.watch(httpClientProvider)),
);

// The sync paths of the API. Each call throws an [AuthFailure] when it does not work.
class SyncApi {
  const SyncApi(this._client);

  final Client _client;

  // What changed in the account after [change].
  Future<SyncPage> pull(Account account, {required int after}) async {
    final response = await sendRequest(
      () => _client.get(
        apiUrl.resolve('/sync/pull?after=$after'),
        headers: account.headers,
      ),
    );
    return switch (jsonDecode(response.body)) {
      final Map<String, dynamic> json => (
        change: json['change'] as int,
        hasMore: json['hasMore'] as bool,
        rows: rowsFromServer(json),
      ),
      _ => throw AuthFailure.server,
    };
  }

  // Returns the change these rows are saved under, and how many the server refused.
  Future<({int change, int refused})> push(
    Account account,
    SyncRows rows,
  ) async {
    final response = await sendRequest(
      () => _client.post(
        apiUrl.resolve('/sync/push'),
        headers: {'content-type': 'application/json', ...account.headers},
        body: jsonEncode(rows.toServer()),
      ),
    );
    return switch (jsonDecode(response.body)) {
      {
        'change': final int change,
        'rejected': final Map<String, dynamic> rejected,
      } =>
        (
          change: change,
          refused: rejected.values.expand((rows) => rows as List).length,
        ),
      _ => throw AuthFailure.server,
    };
  }
}
