import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/notifications/answer_in_background.dart';
import 'package:habit_tracker/core/notifications/overview_time.dart';
import 'package:habit_tracker/core/notifications/sync_notifications.dart';
import 'package:material_ui/material_ui.dart';

// Keeps the notifications in step while the app runs: at the start, after every change of the data or the overview time, and when the app comes back to the front, which also plans the days ahead.
final notificationSyncProvider = Provider<void>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final requests = StreamController<void>();
  // One waiting sync is enough: it reads every change made before it starts.
  var isWaiting = false;
  void request() {
    if (isWaiting) return;
    isWaiting = true;
    requests.add(null);
  }

  // asyncMap runs one sync at a time.
  final syncs = requests.stream
      .asyncMap((_) {
        isWaiting = false;
        return syncNotifications(database);
      })
      .listen(null);
  final changes = database.tableUpdates().listen((_) => request());
  final lifecycle = AppLifecycleListener(onResume: request);
  providerRef.listen(overviewTimeProvider, (_, _) => request());

  // A notification button writes to the database outside the app. A name left by an earlier run would block this one.
  final port = ReceivePort()
    ..listen((_) => database.markTablesUpdated(database.allTables));
  IsolateNameServer.removePortNameMapping(databaseChangedPort);
  IsolateNameServer.registerPortWithName(port.sendPort, databaseChangedPort);

  request();
  providerRef.onDispose(() {
    IsolateNameServer.removePortNameMapping(databaseChangedPort);
    port.close();
    lifecycle.dispose();
    unawaited(changes.cancel());
    unawaited(syncs.cancel());
    unawaited(requests.close());
  });
});
