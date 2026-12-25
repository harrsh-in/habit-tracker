import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_data.dart';
import 'package:nudge/core/usage_data/collection.dart';

const syncingLabel = 'Syncing';

// [syncedToken] is the token of the login whose last sync worked, so a new login never looks synced before its first one. [problem] is why it did not work, for the user. Both are null until the first answer.
typedef SyncStatus = ({String? syncedToken, String? problem});

class SyncNotifier extends Notifier<SyncStatus> {
  Future<void>? _running;

  @override
  SyncStatus build() => (syncedToken: null, problem: null);

  // One at a time: a second call waits for the first. Nothing happens when nobody is logged in.
  Future<void> sync() =>
      _running ??= _sync().whenComplete(() => _running = null);

  Future<void> _sync() async {
    // Not the `future` of the provider: right after a login it still says that nobody is logged in.
    final account = ref.read(accountProvider).value;
    if (account == null) return;
    // A new password gives a new token, and ends the old one.
    bool isCurrent() => ref.read(accountProvider).value?.token == account.token;
    state = (syncedToken: null, problem: null);
    String? problem;
    final sinceStart = Stopwatch()..start();
    try {
      final (:received, :sent) = await syncData(
        ref.read(databaseProvider),
        ref.read(syncApiProvider),
        account,
        isCurrent: isCurrent,
      );
      logLine('Sync finished', {
        'received_count': received,
        'sent_count': sent,
        'milliseconds': sinceStart.elapsedMilliseconds,
      });
    } on AuthFailure catch (failure) {
      logLine('Sync failed', {
        'reason': failure.name,
        'milliseconds': sinceStart.elapsedMilliseconds,
      }, isProblem: true);
      problem = failure.message;
      if (failure == AuthFailure.loggedOut && isCurrent()) {
        await ref.read(accountProvider.notifier).clear();
      }
    } on Object catch (error, stack) {
      reportError(error, stack);
      problem = AuthFailure.server.message;
    }
    // Another login, or a new password, came while this one ran.
    if (!isCurrent() && ref.read(accountProvider).value != null) return _sync();
    state = (
      syncedToken: problem == null ? account.token : null,
      problem: problem,
    );
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);
