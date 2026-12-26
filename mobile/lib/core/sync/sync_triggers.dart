import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/sync/app_in_front.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_in_background.dart';
import 'package:nudge/core/sync/sync_provider.dart';

// Syncs while the app runs: at the start, after a login, after every change, when the app comes back to the front, when the internet is back, once Pro is on, and again after a failure. The plan is read from the server at the start, after a login and on the way back to the front.
final syncTriggersProvider = Provider<void>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final notifier = providerRef.read(syncProvider.notifier);
  final sync = notifier.sync;
  final refreshPlan = providerRef.read(entitlementProvider.notifier).refresh;
  bool isFirstDownload() => providerRef.read(isFirstDownloadProvider);
  // While the app is not in front, the background task does the first download.
  notifier.isPaused = () => !isAppInFront() && isFirstDownload();
  setAppInFront(isInFront: true);
  Timer? changed;
  Timer? retry;

  Future<void> syncChanges() async {
    if (providerRef.read(accountProvider).value == null) return;
    // A sync writes too, and must not start the next one.
    if (await hasUnsent(database)) await sync();
  }

  final changes = database.dataChanges.listen((_) {
    changed?.cancel();
    changed = Timer(syncDelay, syncChanges);
  });
  // What the app cannot finish now goes on in the background.
  Future<void> handOver() async {
    // The background task knows only the saved login, which a new password ends.
    if (providerRef.read(accountProvider.notifier).renewal
        case final renewal?) {
      await renewal;
    }
    if (providerRef.read(accountProvider).value == null) return;
    if (isFirstDownload() || await hasUnsent(database)) {
      await startBackgroundSync();
    }
  }

  final lifecycle = AppLifecycleListener(
    onShow: () => setAppInFront(isInFront: true),
    onHide: () {
      setAppInFront(isInFront: false);
      handOver().ignore();
    },
    onResume: () {
      refreshPlan().ignore();
      sync();
    },
  );
  providerRef
    ..listen(accountProvider.select((saved) => saved.value?.token), (_, token) {
      if (token == null) return;
      // After the build: the download screen can have read the account before, and a sync changes a provider at once.
      scheduleMicrotask(() {
        refreshPlan().ignore();
        sync();
      });
      startDailySync().ignore();
    }, fireImmediately: true)
    ..listen(isProProvider, (_, isPro) {
      if (isPro) sync();
    })
    ..listen(isOnlineProvider, (_, isOnline) {
      if (isOnline.value ?? false) sync();
    })
    ..listen(syncProvider, (_, problem) {
      retry?.cancel();
      if (problem != null) retry = Timer(syncRetryDelay, sync);
    })
    ..onDispose(() {
      setAppInFront(isInFront: false);
      changed?.cancel();
      retry?.cancel();
      lifecycle.dispose();
      unawaited(changes.cancel());
    });
});
