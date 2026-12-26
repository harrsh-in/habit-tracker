import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_data.dart';
import 'package:nudge/core/usage_data/collection.dart';

const syncingLabel = 'Syncing';

// The state says why the last sync did not work, for the user. Null while one runs and after one that worked.
class SyncNotifier extends Notifier<String?> {
  Future<void>? _running;
  // Whether another part of the app runs the sync right now: this one then stops after the request at hand.
  bool Function() isPaused = () => false;

  @override
  String? build() => null;

  // One at a time: a second call waits for the first. Nothing happens when nobody is logged in.
  Future<void> sync() =>
      _running ??= _sync().whenComplete(() => _running = null);

  // For an ended login that a request outside a sync found. Settings shows why.
  Future<void> endLogin(Account refused) async {
    if (await ref.read(accountProvider.notifier).end(refused)) {
      state = AuthFailure.loggedOut.message;
    }
  }

  Future<void> _sync() async {
    // Not the `future` of the provider: right after a login it still says that nobody is logged in.
    final account = ref.read(accountProvider).value;
    if (account == null || isPaused()) return;
    final entitlement = ref.read(entitlementProvider.notifier);
    await ref.read(entitlementProvider.future);
    // Only Pro syncs. The server refuses the rest too.
    if (!ref.read(isProProvider)) {
      state = null;
      return;
    }
    // A new password gives a new token, and ends the old one.
    bool isCurrent() =>
        !isPaused() && ref.read(accountProvider).value?.token == account.token;
    state = null;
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
        await ref.read(accountProvider.notifier).end(account);
      }
      // The server knows better, so the plan of the phone is read again.
      if (failure == AuthFailure.proRequired) await entitlement.refresh();
    } on Object catch (error, stack) {
      reportError(error, stack);
      problem = AuthFailure.server.message;
    }
    // Another login, or a new password, came while this one ran.
    if (!isCurrent() && ref.read(accountProvider).value != null) return _sync();
    state = problem;
  }
}

final syncProvider = NotifierProvider<SyncNotifier, String?>(SyncNotifier.new);
