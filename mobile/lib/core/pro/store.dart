import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The products of Play Console, the same as in api/src/contracts/purchase.ts.
const subscriptionId = 'pro';
const _lifetimeId = 'pro_lifetime';

const _paymentFailed = 'The payment did not go through. Try again.';
const _playFailed = 'Google Play did not answer. Try again.';
const _nothingToRestore = 'No purchase found on this Google account.';
const _boughtElsewhere =
    'Your subscription was bought with another Google account. Change the plan from that one.';

final inAppPurchaseProvider = Provider(
  (_) => InAppPurchase.instance, // coverage:ignore-line
);

// The plans Google Play sells here, with their prices. Fails unless all of them can be read.
final plansProvider =
    FutureProvider.autoDispose<Map<Plan, GooglePlayProductDetails>>(
      (providerRef) async {
        final response = await providerRef
            .watch(inAppPurchaseProvider)
            .queryProductDetails({subscriptionId, _lifetimeId});
        final plans = {
          for (final product
              in response.productDetails.cast<GooglePlayProductDetails>())
            ?_planOf(product): product,
        };
        if (plans.length < Plan.values.length) {
          throw StateError('Google Play did not give every plan');
        }
        return plans;
      },
      // The user tries again with a button.
      retry: (_, _) => null,
    );

// A subscription comes once for each base plan and offer. An offer has its own prices, and none is planned.
Plan? _planOf(GooglePlayProductDetails product) =>
    switch (product.subscriptionIndex) {
      null => Plan.lifetime,
      final index =>
        switch (product.productDetails.subscriptionOfferDetails?[index]) {
          final offer? when offer.offerId == null =>
            Plan.values.asNameMap()[offer.basePlanId],
          _ => null,
        },
    };

// What came of the last step with Google Play. [isPending] is a payment it has not confirmed yet.
typedef StoreState = ({bool isBusy, bool isPending, String? problem});

const StoreState _idle = (isBusy: false, isPending: false, problem: null);
const StoreState _busy = (isBusy: true, isPending: false, problem: null);

// Buys and restores through Google Play, and tells the server about each purchase.
class StoreNotifier extends Notifier<StoreState> {
  @override
  StoreState build() {
    final updates = ref
        .watch(inAppPurchaseProvider)
        .purchaseStream
        .listen(_take);
    ref.onDispose(updates.cancel);
    // After the build, which cannot change the state.
    scheduleMicrotask(_reportUnfinished);
    return _idle;
  }

  InAppPurchase get _store => ref.read(inAppPurchaseProvider);

  // Buys [plan] for the logged-in account, or changes the running subscription to it.
  Future<void> buy(Plan plan, GooglePlayProductDetails product) async {
    final account = ref.read(accountProvider).value;
    if (account == null) return;
    final current = ref.read(isProProvider)
        ? ref.read(entitlementProvider).value?.plan
        : null;
    state = _busy;
    GooglePlayPurchaseDetails? old;
    if (plan != Plan.lifetime && current != null && current != Plan.lifetime) {
      final owned = await _owned();
      if (owned == null) return _fail(_playFailed);
      old = owned
          .where((purchase) => purchase.productID == subscriptionId)
          .firstOrNull;
      // Without the old one, Google would sell a second subscription.
      if (old == null) return _fail(_boughtElsewhere);
    }
    logEvent(UsageEvent.purchaseStarted, {'plan': plan.name});
    var isOpen = false;
    try {
      isOpen = await _store.buyNonConsumable(
        purchaseParam: GooglePlayPurchaseParam(
          productDetails: product,
          applicationUserName: account.userId,
          changeSubscriptionParam: old == null
              ? null
              : ChangeSubscriptionParam(
                  oldPurchaseDetails: old,
                  // The only two modes that work inside one subscription.
                  replacementMode: plan == Plan.yearly
                      ? ReplacementMode.chargeFullPrice
                      : ReplacementMode.withoutProration,
                ),
        ),
      );
    } on PlatformException catch (error, stack) {
      reportError(error, stack);
    }
    // The answer of the payment comes on the purchase stream.
    if (isOpen) {
      state = _idle;
    } else {
      _failPayment();
    }
  }

  // Gives the logged-in account what this Google account has bought.
  Future<void> restore() async {
    state = _busy;
    final owned = await _owned();
    if (owned == null) return _fail(_playFailed);
    if (owned.isEmpty) return _fail(_nothingToRestore);
    await _report(owned);
    if (state.problem == null && !state.isPending) {
      logEvent(UsageEvent.purchaseRestored);
    }
  }

  void _fail(String problem) =>
      state = (isBusy: false, isPending: false, problem: problem);

  void _failPayment() {
    logEvent(UsageEvent.purchaseFailed);
    _fail(_paymentFailed);
  }

  // A change of the plan that waits for its payment is not paid yet either.
  bool _isPaid(GooglePlayPurchaseDetails purchase) {
    final bought = purchase.billingClientPurchase;
    return bought.pendingPurchaseUpdate == null &&
        bought.purchaseState == PurchaseStateWrapper.purchased;
  }

  // What this Google account has bought and not lost, or null when Google Play cannot be asked.
  Future<List<GooglePlayPurchaseDetails>?> _owned() async {
    final answer = await _store
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    return answer.error == null ? answer.pastPurchases : null;
  }

  // At each start: a payment that waits, or one the server has not taken yet.
  Future<void> _reportUnfinished() async {
    if (await ref.read(accountProvider.future) == null) return;
    await _report([
      for (final purchase in await _owned() ?? <GooglePlayPurchaseDetails>[])
        if (purchase.pendingCompletePurchase ||
            purchase.billingClientPurchase.pendingPurchaseUpdate != null)
          purchase,
    ]);
  }

  void _take(List<PurchaseDetails> updates) {
    // A closed payment sheet needs nothing.
    if (updates.any((update) => update.status == PurchaseStatus.error)) {
      return _failPayment();
    }
    final purchases = updates.whereType<GooglePlayPurchaseDetails>().toList();
    // Only here, as each start reports a waiting payment again.
    for (final purchase in purchases) {
      if (!_isPaid(purchase)) {
        logEvent(UsageEvent.purchasePending, {'product': purchase.productID});
      }
    }
    _report(purchases);
  }

  // Tells the server about [purchases], and closes each paid one it took, as Google refunds one that stays open.
  Future<void> _report(List<GooglePlayPurchaseDetails> purchases) async {
    if (purchases.isEmpty) return;
    state = _busy;
    var isPending = false;
    String? problem;
    for (final purchase in purchases) {
      // A change of the plan that waits for its payment has a token of its own.
      final update = purchase.billingClientPurchase.pendingPurchaseUpdate;
      final isPaid = _isPaid(purchase);
      isPending |= !isPaid;
      try {
        final isTaken = await ref
            .read(entitlementProvider.notifier)
            .report(
              productId: update?.products.first ?? purchase.productID,
              purchaseToken:
                  update?.purchaseToken ??
                  purchase.verificationData.serverVerificationData,
            );
        if (isTaken && isPaid && purchase.pendingCompletePurchase) {
          await _store.completePurchase(purchase);
          logEvent(UsageEvent.purchaseDone, {'product': purchase.productID});
        }
      } on AuthFailure catch (failure) {
        problem = failure.message;
      } on Object catch (error, stack) {
        reportError(error, stack);
        problem = AuthFailure.server.message;
      }
    }
    state = (isBusy: false, isPending: isPending, problem: problem);
  }
}

final storeProvider = NotifierProvider<StoreNotifier, StoreState>(
  StoreNotifier.new,
);
