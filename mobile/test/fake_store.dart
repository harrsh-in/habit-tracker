import 'dart:async';

import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatformAddition;
import 'package:nudge/core/app_name.dart';

ProductDetailsWrapper _product(
  String id, {
  List<SubscriptionOfferDetailsWrapper>? offers,
  OneTimePurchaseOfferDetailsWrapper? oneTime,
}) => ProductDetailsWrapper(
  description: '',
  name: id,
  title: id,
  productId: id,
  productType: offers == null ? ProductType.inapp : ProductType.subs,
  subscriptionOfferDetails: offers,
  oneTimePurchaseOfferDetails: oneTime,
);

SubscriptionOfferDetailsWrapper _offer(
  String basePlanId,
  String price, {
  String? offerId,
}) => SubscriptionOfferDetailsWrapper(
  basePlanId: basePlanId,
  offerId: offerId,
  offerTags: const [],
  offerIdToken: 'token-$basePlanId${offerId ?? ''}',
  pricingPhases: [
    PricingPhaseWrapper(
      billingCycleCount: 0,
      billingPeriod: 'P1M',
      formattedPrice: price,
      priceAmountMicros: 1000000,
      priceCurrencyCode: 'INR',
      recurrenceMode: RecurrenceMode.infiniteRecurring,
    ),
  ],
);

// What Play Console has, with prices as Google Play would show them in India.
List<ProductDetails> playProducts() => [
  ...GooglePlayProductDetails.fromProductDetails(
    _product(
      'pro_lifetime',
      oneTime: const OneTimePurchaseOfferDetailsWrapper(
        formattedPrice: '₹1,299',
        priceAmountMicros: 1299000000,
        priceCurrencyCode: 'INR',
      ),
    ),
  ),
  ...GooglePlayProductDetails.fromProductDetails(
    _product(
      'pro',
      offers: [
        _offer('monthly', '₹79'),
        _offer('yearly', '₹499'),
        // A discount, which the app leaves out.
        _offer('yearly', '₹1', offerId: 'intro'),
      ],
    ),
  ),
];

// A purchase of this Google account. [next] is the token of a change of the plan that waits for its payment.
GooglePlayPurchaseDetails playPurchase({
  String productId = 'pro',
  String token = 'token-1',
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
  bool isAcknowledged = false,
  String? next,
}) => GooglePlayPurchaseDetails.fromPurchase(
  PurchaseWrapper(
    orderId: 'order',
    packageName: applicationId,
    purchaseTime: 0,
    purchaseToken: token,
    signature: '',
    products: [productId],
    isAutoRenewing: true,
    originalJson: '',
    isAcknowledged: isAcknowledged,
    purchaseState: state,
    pendingPurchaseUpdate: next == null
        ? null
        : PendingPurchaseUpdateWrapper(
            purchaseToken: next,
            products: [productId],
          ),
  ),
).single;

// Stands in for Google Play.
class FakeStore implements InAppPurchase {
  final _updates = StreamController<List<PurchaseDetails>>.broadcast();
  List<ProductDetails> products = playProducts();
  // What this Google account has bought.
  List<GooglePlayPurchaseDetails> owned = [];
  // Whether Google Play answers, and opens its payment sheet.
  bool isReachable = true;
  bool opensSheet = true;
  bool failsSheet = false;
  final bought = <GooglePlayPurchaseParam>[];
  final completed = <PurchaseDetails>[];

  // What Google Play says after the payment sheet, or on its own.
  void send(List<PurchaseDetails> updates) => _updates.add(updates);

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _updates.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async => ProductDetailsResponse(
    productDetails: isReachable ? products : [],
    notFoundIDs: [],
  );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought.add(purchaseParam as GooglePlayPurchaseParam);
    if (failsSheet) throw PlatformException(code: 'channel-error');
    return opensSheet;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  T getPlatformAddition<T extends InAppPurchasePlatformAddition?>() =>
      _FakeAddition(this) as T;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAddition implements InAppPurchaseAndroidPlatformAddition {
  _FakeAddition(this.store);

  final FakeStore store;

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async => QueryPurchaseDetailsResponse(
    pastPurchases: store.isReachable ? store.owned : [],
    error: store.isReachable
        ? null
        : IAPError(source: 'google_play', code: 'error', message: ''),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
