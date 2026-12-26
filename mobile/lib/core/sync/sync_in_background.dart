import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/start_background.dart';
import 'package:nudge/core/sync/app_in_front.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/write_in_background.dart';
import 'package:workmanager/workmanager.dart';

const _task = 'sync';

// Syncs while the app is not in front, also after it was swiped away: the rest of a first download, or changes that are not sent yet. Android decides when it runs. A force stop ends it, and the next open goes on.
Future<void> startBackgroundSync() => Workmanager().registerOneOffTask(
  _task,
  _task,
  constraints: Constraints(networkType: NetworkType.connected),
  // After one that is running, which may have read the rows already.
  existingWorkPolicy: ExistingWorkPolicy.update,
);

// The same once a day, also with the app closed, so the plan of the account stays known. The first run waits a day, as the app reads the plan at each start.
Future<void> startDailySync() => Workmanager().registerPeriodicTask(
  'daily_sync',
  _task,
  frequency: const Duration(days: 1),
  initialDelay: const Duration(days: 1),
  constraints: Constraints(networkType: NetworkType.connected),
  existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
);

// Android runs this apart from the app, so it opens the database on its own. It needs the phone's plugins and Keystore, so no test on the computer can run it.
// coverage:ignore-start
@pragma('vm:entry-point')
void syncInBackground() => Workmanager().executeTask((_, _) async {
  await startBackground();
  final database = AppDatabase();
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(database)],
  );
  try {
    return await finishSync(container);
  } finally {
    container.dispose();
  }
});
// coverage:ignore-end

// Syncs while the app is not in front, and closes the database. False when it did not finish, so Android tries again.
Future<bool> finishSync(ProviderContainer container) async {
  var isDone = true;
  await writeInBackground(container.read(databaseProvider), () async {
    await container.read(accountProvider.future);
    // In front, the app reads the plan itself.
    if (!isAppInFront()) {
      await container.read(entitlementProvider.notifier).refresh();
    }
    final sync = container.read(syncProvider.notifier)..isPaused = isAppInFront;
    await sync.sync();
    isDone = container.read(syncProvider) == null;
  });
  return isDone;
}
