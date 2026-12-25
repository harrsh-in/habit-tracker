import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';

// One for all requests to the API, so they share a connection.
final httpClientProvider = Provider((providerRef) {
  final client = Client();
  providerRef.onDispose(client.close);
  return client;
});
