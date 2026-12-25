import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/sync/sync_rows.dart';

// Syncs while the app runs: at the start, after a login, after every change, when the app comes back to the front, when the internet is back, and again after a failure.
final syncTriggersProvider = Provider<void>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final sync = providerRef.read(syncProvider.notifier).sync;
  Timer? changed;
  Timer? retry;

  Future<void> syncChanges() async {
    if (providerRef.read(accountProvider).value == null) return;
    // A sync writes too, and must not start the next one.
    if (!(await unsentRows(database)).isEmpty) await sync();
  }

  final changes = database.tableUpdates().listen((_) {
    changed?.cancel();
    changed = Timer(syncDelay, syncChanges);
  });
  final lifecycle = AppLifecycleListener(onResume: sync);
  providerRef
    ..listen(accountProvider.select((saved) => saved.value?.token), (_, token) {
      if (token != null) sync();
    }, fireImmediately: true)
    ..listen(isOnlineProvider, (_, isOnline) {
      if (isOnline.value ?? false) sync();
    })
    ..listen(syncProvider, (_, status) {
      retry?.cancel();
      if (status.problem != null) retry = Timer(syncRetryDelay, sync);
    })
    ..onDispose(() {
      changed?.cancel();
      retry?.cancel();
      lifecycle.dispose();
      unawaited(changes.cancel());
    });
});
