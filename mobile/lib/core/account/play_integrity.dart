import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The number of the Google Cloud project that Play Console is linked to. It is not a secret. A test sets 0, and the app then asks Google for nothing.
final playCloudProjectProvider = Provider((providerRef) => 104591999823);

final playIntegrityProvider = Provider(
  (providerRef) => PlayIntegrity(providerRef.watch(playCloudProjectProvider)),
);

// The other side is android/app/src/main/kotlin/com/harrsh/nudge/PlayIntegrity.kt.
const _channel = MethodChannel('nudge/integrity');

// Proofs from Google Play that a request comes from this app.
class PlayIntegrity {
  const PlayIntegrity(this._cloudProject);

  final int _cloudProject;

  // Takes some seconds the first time, so it is done before a proof is needed.
  Future<void> prepare() => _ask('prepare', const {});

  // A proof for a request with [content], or null. The server decides what to do with a request without one.
  Future<String?> token(String content) =>
      _ask('token', {'requestHash': '${sha256.convert(utf8.encode(content))}'});

  Future<String?> _ask(String method, Map<String, Object> arguments) async {
    if (_cloudProject == 0) return null;
    try {
      return await _channel
          .invokeMethod<String>(method, {
            'cloudProject': _cloudProject,
            ...arguments,
          })
          .timeout(requestTimeout);
    } on Exception catch (exception) {
      logLine('Play Integrity failed', {
        'reason': exception is PlatformException ? exception.code : 'no_answer',
      }, isProblem: true);
      return null;
    }
  }
}
