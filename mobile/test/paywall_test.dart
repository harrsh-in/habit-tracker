import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/pro/store.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/features/account/log_in_screen.dart';
import 'package:nudge/features/account/sign_up_screen.dart';
import 'package:nudge/features/account/verify_email_screen.dart';
import 'package:nudge/features/paywall/paywall_screen.dart';
import 'package:nudge/features/settings/settings_screen.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'fake_phone.dart';
import 'fake_server.dart';
import 'fake_store.dart';
import 'pump_account.dart';
import 'pump_today.dart'
    show inside, loadDatabase, sidewaysPhone, tapAndSettle, useLargeText;

const _logInPath = '/sign-in/email';
const _reportPath = '/purchases';

Map<String, Object?> _yearlyPro([String status = 'active']) => {
  ...monthlyPro(DateTime(2099), status: status, isRenewing: true),
  'plan': 'yearly',
};

String _report(String token, [String productId = 'pro']) =>
    '$_reportPath {"productId":"$productId","purchaseToken":"$token"}';

FakeStore get _store => fakePhone.store;

// Opens the paywall on a phone whose plan is [plan], logged in unless told otherwise.
Future<ProviderContainer> _pumpPaywall(
  WidgetTester tester, {
  Map<String, Object?>? plan,
  bool isLoggedIn = true,
}) async {
  if (plan == null) {
    fakePhone.stored.remove('entitlement');
  } else {
    fakePhone.stored['entitlement'] = jsonEncode(plan);
  }
  final container = await pumpAccount(tester, isLoggedIn: isLoggedIn);
  fakeServer.answers[planPath] = planAnswer(plan);
  container.read(routerProvider).pushNamed(AppRoute.paywall.name).ignore();
  await loadDatabase(tester);
  return container;
}

// Taps a button or a link of the paywall, which can be below the screen.
Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await loadDatabase(tester);
}

// Google Play tells the app of [updates].
Future<void> _send(WidgetTester tester, List<PurchaseDetails> updates) async {
  _store.send(updates);
  await loadDatabase(tester);
}

// Google Play confirms [purchase], and the server takes it as [plan].
Future<void> _paid(
  WidgetTester tester,
  GooglePlayPurchaseDetails purchase,
  Map<String, Object?> plan,
) async {
  fakeServer.answers[_reportPath] = planAnswer(plan);
  await _send(tester, [purchase]);
}

// From the sign up page to a login.
Future<void> _logInInstead(WidgetTester tester) async {
  await tester.ensureVisible(find.textContaining('Have an account?'));
  await tester.pumpAndSettle();
  await tapAndSettle(tester, find.textContaining('Have an account?'));
  await _logIn(tester);
}

// Fills the log in page and sends it.
Future<void> _logIn(WidgetTester tester) async {
  await fillLogIn(tester);
  fakeServer.answers[_logInPath] = loggedInAnswer;
  await submit(tester);
  await loadDatabase(tester);
}

bool _isContinueOn(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
        .onPressed !=
    null;

void main() {
  testWidgets('the paywall shows every plan, yearly picked, with its terms', (
    tester,
  ) async {
    await _pumpPaywall(tester);
    for (final text in [
      'Nudge Pro',
      '₹79 / month',
      '₹499 / year',
      '₹1,299 once',
      '₹499 every year. Renews automatically until you cancel in Google Play.',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    // The discount of the store is not offered.
    expect(find.textContaining('₹1 '), findsNothing);

    await _tap(tester, 'Lifetime');
    expect(find.text('₹1,299 paid once. Nothing renews.'), findsOneWidget);
    await _tap(tester, 'Monthly');
    await _tap(tester, 'Continue');
    final purchase = _store.bought.single;
    expect(purchase.applicationUserName, testAccount.userId);
    expect(
      (purchase.productDetails as GooglePlayProductDetails).offerToken,
      'token-monthly',
    );
    expect(purchase.changeSubscriptionParam, isNull);
  });

  testWidgets('with no prices the paywall says so, and tries again', (
    tester,
  ) async {
    _store.isReachable = false;
    await _pumpPaywall(tester);
    expect(
      find.text('Could not get the prices from Google Play.'),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsNothing);
    expect(find.text('Restore purchases'), findsOneWidget);

    _store.isReachable = true;
    await _tap(tester, 'Try again');
    expect(find.text('₹499 / year'), findsOneWidget);
  });

  testWidgets('a paid purchase goes to the server, then Pro is on', (
    tester,
  ) async {
    final container = await _pumpPaywall(tester);
    await _tap(tester, 'Continue');
    await _paid(tester, playPurchase(), _yearlyPro());

    expect(fakeServer.log.last, _report('token-1'));
    expect(_store.completed, hasLength(1));
    expect(container.read(isProProvider), isTrue);
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.text('Nudge Pro is on.'), findsOneWidget);
  });

  testWidgets('a pending payment is reported at once, and gives no Pro', (
    tester,
  ) async {
    final container = await _pumpPaywall(tester);
    await _paid(
      tester,
      playPurchase(state: PurchaseStateWrapper.pending),
      _yearlyPro('pending'),
    );

    expect(fakeServer.log.last, _report('token-1'));
    expect(_store.completed, isEmpty);
    expect(container.read(isProProvider), isFalse);
    expect(find.textContaining('Your payment is pending.'), findsOneWidget);
    expect(_isContinueOn(tester), isFalse);
  });

  testWidgets('a failed payment says so, a closed one does not', (
    tester,
  ) async {
    await _pumpPaywall(tester);
    final update = PurchaseDetails(
      productID: '',
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'google_play',
      ),
      transactionDate: null,
      status: PurchaseStatus.canceled,
    );
    await _send(tester, [update]);
    expect(find.byType(SnackBar), findsNothing);

    await _send(tester, [update..status = PurchaseStatus.error]);
    expect(
      find.text('The payment did not go through. Try again.'),
      findsOneWidget,
    );
    expect(fakeServer.log, isEmpty);
    expect(_isContinueOn(tester), isTrue);
  });

  for (final (name, set) in <(String, void Function(FakeStore))>[
    ('does not open', (store) => store.opensSheet = false),
    ('breaks', (store) => store.failsSheet = true),
  ]) {
    testWidgets('a payment sheet that $name says so', (tester) async {
      set(_store);
      await _pumpPaywall(tester);
      await _tap(tester, 'Continue');
      expect(
        find.text('The payment did not go through. Try again.'),
        findsOneWidget,
      );
    });
  }

  for (final (answer, message) in [
    (refusal('PURCHASE_TAKEN', 409), AuthFailure.purchaseTaken.message),
    (refusal('PURCHASE_NOT_FOUND'), AuthFailure.purchaseNotFound.message),
  ]) {
    testWidgets('a purchase refused as "$message" gives no Pro', (
      tester,
    ) async {
      final container = await _pumpPaywall(tester);
      fakeServer.answers[_reportPath] = answer;
      await _send(tester, [playPurchase()]);

      expect(find.text(message), findsOneWidget);
      expect(_store.completed, isEmpty);
      expect(container.read(isProProvider), isFalse);
    });
  }

  testWidgets('a purchase the phone cannot close says so', (tester) async {
    await _pumpPaywall(tester);
    fakePhone.canStore = false;
    await _paid(tester, playPurchase(), _yearlyPro());
    expect(find.text(AuthFailure.server.message), findsOneWidget);
    expect(_store.completed, isEmpty);
  });

  testWidgets('a purchase without a login is left for later', (tester) async {
    await _pumpPaywall(tester, isLoggedIn: false);
    await _paid(tester, playPurchase(), _yearlyPro());
    expect(fakeServer.log, isEmpty);
    expect(_store.completed, isEmpty);
  });

  testWidgets('without a login, sign-up and the code lead to the payment', (
    tester,
  ) async {
    await pumpAccount(tester);
    fakeServer.answers[planPath] = planAnswer(null);
    await openPaywall(tester);
    await _tap(tester, 'Monthly');
    await _tap(tester, 'Continue');
    expect(find.text('Monthly plan: ₹79 / month'), findsOneWidget);
    expect(find.textContaining('within 48 hours'), findsOneWidget);

    await type(tester, field('Name'), testName);
    await type(tester, field('Email'), testEmail);
    await type(tester, field('Password'), testPassword);
    await submit(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    fakeServer.answers['/email-otp/verify-email'] = loggedInAnswer;
    await type(tester, codeField, '123456');
    await loadDatabase(tester);

    // Back on the paywall, with the payment sheet open.
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(_store.bought.single.productDetails.price, '₹79');
    expect(_store.bought.single.applicationUserName, testAccount.userId);
  });

  testWidgets('sign-up opens only from the paywall, and leads to the log in', (
    tester,
  ) async {
    await pumpAccount(tester);
    await openSignUp(tester);
    await tester.ensureVisible(find.textContaining('Have an account?'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.textContaining('Have an account?'));
    expect(find.byType(SignUpScreen), findsNothing);
    expect(find.byType(LogInScreen), findsOneWidget);

    // Back to the paywall below, not to a second one.
    await tapAndSettle(tester, find.textContaining('No account yet?'));
    expect(find.byType(LogInScreen), findsNothing);
    await tapAndSettle(tester, find.byType(CloseButton));
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('back from the code of a sign-up leads to the log in', (
    tester,
  ) async {
    await pumpAccount(tester);
    await fillSignUp(tester);
    await submit(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(LogInScreen), findsOneWidget);
  });

  for (final (name, plan, buys, isClosed) in [
    ('without Pro leads to the payment', null, 1, false),
    ('with a pending payment waits', _yearlyPro('pending'), 0, false),
    ('with Pro closes the paywall', _yearlyPro(), 0, true),
  ]) {
    testWidgets('a login $name', (tester) async {
      await _pumpPaywall(tester, isLoggedIn: false);
      fakeServer.answers[planPath] = planAnswer(plan);
      await _tap(tester, 'Continue');
      await _logInInstead(tester);

      expect(find.byType(LogInScreen), findsNothing);
      expect(_store.bought, hasLength(buys));
      expect(
        find.byType(PaywallScreen),
        isClosed ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('a restore logs in first, then gives back what was bought', (
    tester,
  ) async {
    _store.owned = [
      playPurchase(productId: 'pro_lifetime', isAcknowledged: true),
    ];
    final container = await _pumpPaywall(tester, isLoggedIn: false);
    await _tap(tester, 'Restore purchases');
    fakeServer.answers[_reportPath] = planAnswer(lifetimePro);
    await _logIn(tester);

    expect(fakeServer.log.last, _report('token-1', 'pro_lifetime'));
    expect(_store.completed, isEmpty);
    expect(container.read(isProProvider), isTrue);
    expect(find.byType(PaywallScreen), findsNothing);
  });

  testWidgets('a restore with nothing to give back says why', (tester) async {
    await _pumpPaywall(tester);
    await _tap(tester, 'Restore purchases');
    expect(
      find.text('No purchase found on this Google account.'),
      findsOneWidget,
    );
    _store.isReachable = false;
    await _tap(tester, 'Restore purchases');
    expect(find.text('Google Play did not answer. Try again.'), findsOneWidget);
  });

  for (final (current, picked, mode) in [
    ('monthly', 'Yearly', ReplacementMode.chargeFullPrice),
    ('yearly', 'Monthly', ReplacementMode.withoutProration),
  ]) {
    testWidgets('a change to $picked uses $mode', (tester) async {
      final old = playPurchase(isAcknowledged: true);
      _store.owned = [old];
      await _pumpPaywall(tester, plan: {..._yearlyPro(), 'plan': current});
      // The running plan is picked, and cannot be bought again.
      expect(find.text('This is your plan.'), findsOneWidget);
      expect(_isContinueOn(tester), isFalse);

      await _tap(tester, picked);
      await _tap(tester, 'Continue');
      final change = _store.bought.single.changeSubscriptionParam;
      expect(change?.oldPurchaseDetails, old);
      expect(change?.replacementMode, mode);

      // The new plan closes the paywall.
      await _paid(tester, playPurchase(token: 'token-2'), {
        ..._yearlyPro(),
        'plan': picked.toLowerCase(),
      });
      expect(find.byType(PaywallScreen), findsNothing);
    });
  }

  testWidgets('a plan of another Google account is not bought twice', (
    tester,
  ) async {
    await _pumpPaywall(tester, plan: _yearlyPro());
    await _tap(tester, 'Monthly');
    await _tap(tester, 'Continue');
    expect(find.textContaining('another Google account'), findsOneWidget);
    expect(_store.bought, isEmpty);
  });

  testWidgets('a change of the plan while Google Play is down says so', (
    tester,
  ) async {
    await _pumpPaywall(tester, plan: _yearlyPro());
    await _tap(tester, 'Monthly');
    _store.isReachable = false;
    await _tap(tester, 'Continue');
    expect(find.text('Google Play did not answer. Try again.'), findsOneWidget);
    expect(_store.bought, isEmpty);
  });

  testWidgets('a change of the plan that waits for its payment says so', (
    tester,
  ) async {
    await _pumpPaywall(tester, plan: _yearlyPro());
    await _paid(
      tester,
      playPurchase(isAcknowledged: true, next: 'token-2'),
      _yearlyPro(),
    );
    expect(fakeServer.log.last, _report('token-2'));
    expect(find.textContaining('Your payment is pending.'), findsOneWidget);
  });

  testWidgets('lifetime Pro has nothing more to buy', (tester) async {
    await _pumpPaywall(tester, plan: lifetimePro);
    expect(find.text('You have lifetime Pro.'), findsOneWidget);
    expect(_isContinueOn(tester), isFalse);
  });

  for (final (answer, opened) in [('Manage or cancel', 1), ('Later', 0)]) {
    testWidgets('lifetime beside a subscription warns, then "$answer"', (
      tester,
    ) async {
      final browser = FakeBrowser();
      UrlLauncherPlatform.instance = browser;
      await _pumpPaywall(tester);
      await _paid(tester, playPurchase(productId: 'pro_lifetime'), {
        ...lifetimePro,
        'isRenewing': true,
      });
      expect(find.text('Cancel your subscription'), findsOneWidget);

      await tapAndSettle(tester, inside(DialogFrame, find.text(answer)));
      expect(browser.opened, hasLength(opened));
      expect(find.byType(PaywallScreen), findsNothing);
    });
  }

  testWidgets('each start reports what waits for the server', (tester) async {
    _store.owned = [
      playPurchase(token: 'closed', isAcknowledged: true),
      playPurchase(token: 'open'),
      playPurchase(token: 'waits', state: PurchaseStateWrapper.pending),
    ];
    final container = await pumpAccount(tester, isLoggedIn: true);
    fakeServer.answers[_reportPath] = planAnswer(_yearlyPro());
    container.listen(storeProvider, (_, _) {});
    await loadDatabase(tester);

    expect(fakeServer.log, [_report('open'), _report('waits')]);
    expect(_store.completed, hasLength(1));
  });

  testWidgets('the paywall links to Google Play and the privacy policy', (
    tester,
  ) async {
    final browser = FakeBrowser();
    UrlLauncherPlatform.instance = browser;
    await _pumpPaywall(tester);
    await _tap(tester, 'Manage or cancel');
    await _tap(tester, 'Privacy policy');
    expect(browser.opened, [
      'https://play.google.com/store/account/subscriptions?sku=pro&package=com.harrsh.nudge',
      'https://nudge.harrsh.com/privacy',
    ]);
  });

  for (final size in [const Size(360, 640), sidewaysPhone]) {
    testWidgets('the paywall fits large text on $size', (tester) async {
      await _pumpPaywall(tester);
      useLargeText(tester, size: size);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Privacy policy'), 100);
      expect(tester.takeException(), isNull);
    });
  }
}
