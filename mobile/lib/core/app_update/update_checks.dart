import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/api_client.dart';
import 'package:nudge/core/account/send_request.dart';
import 'package:nudge/core/app_update/is_older_version.dart';
import 'package:nudge/core/app_update/update_required_provider.dart';
import 'package:nudge/core/app_version.dart';

const appConfigPath = '/app-config';

// Asks the server at the start, and each time the app comes back, which versions it still takes.
final updateChecksProvider = Provider<void>((providerRef) {
  final client = providerRef.watch(apiClientProvider);
  final lock = providerRef.read(isUpdateRequiredProvider.notifier);

  Future<void> check() async {
    try {
      final response = await sendRequest(appConfigPath, client.get);
      if (jsonDecode(response.body) case {
        'minAndroidVersion': final String minimumVersion,
        'isForceUpdateEnabled': final bool isEnabled,
      }) {
        final version = await providerRef.read(appVersionProvider.future);
        lock.setRequired(
          isRequired: isEnabled && isOlderVersion(version, minimumVersion),
        );
      }
    } on Exception {
      // No internet, a slow or a broken answer: nobody is locked out for that.
    }
  }

  final lifecycle = AppLifecycleListener(onResume: check);
  providerRef.onDispose(lifecycle.dispose);
  check();
});
