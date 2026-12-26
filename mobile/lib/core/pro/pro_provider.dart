import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/pro/purchase_api.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';

// What the account has bought, as saved on the phone.
class EntitlementNotifier extends AsyncNotifier<Entitlement?> {
  @override
  Future<Entitlement?> build() => readEntitlement();

  // Asks the server what the logged-in account has, or [login], which is not saved yet. The saved answer stays when that does not work.
  // Asks the server what the logged-in account has, or [login], which is not saved yet. The saved answer stays when that does not work.
  Future<void> refresh([Account? login]) async {
    await future;
    final account = login ?? await ref.read(accountProvider.future);
    if (account == null) return;
    try {
      await _ask(
        account,
        (api) => api.entitlement(account),
        isNewLogin: login != null,
      );
    } on AuthFailure {
      // The saved answer stays.
    } on Object catch (error, stack) {
      reportError(error, stack);
    }
  }

  // Tells the server about a purchase of the logged-in account. False when nobody is logged in. Throws an [AuthFailure] when the server does not take it.
  Future<bool> report({
    required String productId,
    required String purchaseToken,
  }) async {
    await future;
    final account = await ref.read(accountProvider.future);
    if (account == null) return false;
    await _ask(
      account,
      (api) => api.report(
        account,
        productId: productId,
        purchaseToken: purchaseToken,
      ),
    );
    return true;
  }

  // Saves what the server answers [request] about [account].
  Future<void> _ask(
    Account account,
    Future<Entitlement?> Function(PurchaseApi api) request, {
    bool isNewLogin = false,
  }) async {
    bool isCurrent() => ref.read(accountProvider).value?.token == account.token;
    try {
      final latest = await request(ref.read(purchaseApiProvider));
      // A logout or another login can come while the server answers.
      if (isNewLogin || isCurrent()) await saveEntitlement(latest);
    } on AuthFailure catch (failure) {
      // Such as for an account that was deleted, as it was not paid.
      if (failure == AuthFailure.loggedOut && isCurrent()) {
        await ref.read(syncProvider.notifier).endLogin();
      }
      rethrow;
    } finally {
      // Also after a failure, as the background task can have saved a newer one.
      state = AsyncData(await readEntitlement());
    }
  }

  Future<void> clear() async {
    await future;
    await saveEntitlement(null);
    state = const AsyncData(null);
  }
}

final entitlementProvider =
    AsyncNotifierProvider<EntitlementNotifier, Entitlement?>(
      EntitlementNotifier.new,
    );

// Whether Pro is on. Watches the day, as the access ends at midnight.
final isProProvider = Provider<bool>((providerRef) {
  providerRef.watch(todayProvider);
  final saved = providerRef.watch(entitlementProvider).value;
  return saved?.hasAccessAt(clock.now()) ?? false;
});
