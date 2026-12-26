import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/play_integrity.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/http_client.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/sync/first_download.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/sync/sync_triggers.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/main.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'fake_web_view.dart';
import 'finders.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart' show loadDatabase, type;
import 'test_database.dart';

export 'finders.dart' show field;
export 'pump_today.dart' show type;

late FakeServer fakeServer;
late FakeWebView fakeWebView;
late AppDatabase accountDatabase;

// Opens the whole app on Settings, with a new server. It syncs on its own only when [syncs]. The screen of the first download shows only when [locks], with its animation standing still.
Future<ProviderContainer> pumpAccount(
  WidgetTester tester, {
  bool isLoggedIn = false,
  bool syncs = false,
  bool locks = false,
}) async {
  if (locks) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  if (isLoggedIn) {
    fakePhone.stored['account'] = jsonEncode(testAccount);
  }
  fakeServer = FakeServer();
  WebViewPlatform.instance = fakeWebView = FakeWebView();
  accountDatabase = widgetDatabase(tester);
  final container = databaseContainer(accountDatabase, [
    httpClientProvider.overrideWithValue(fakeServer.client),
    // No Google Play on the computer.
    playCloudProjectProvider.overrideWithValue(0),
    if (!locks) isFirstDownloadProvider.overrideWithValue(false),
  ]);
  if (syncs) container.listen(syncTriggersProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NudgeApp()),
  );
  container.read(routerProvider).goNamed(AppRoute.settings.name);
  await loadDatabase(tester);
  return container;
}

// Starts a sync, as the app does on its own, and waits for its answer.
Future<void> syncNow(WidgetTester tester, ProviderContainer container) async {
  container.read(syncProvider.notifier).sync().ignore();
  await loadDatabase(tester);
}

// Adds the item of [habitItem], as a change by the user.
Future<void> addHabit(WidgetTester tester) async {
  await tester.runAsync(
    () => accountDatabase.into(accountDatabase.actions).insert(habitItem()),
  );
  await loadDatabase(tester);
}

Future<int?> countItems(WidgetTester tester) => tester.runAsync(
  () async =>
      (await accountDatabase.select(accountDatabase.actions).get()).length,
);

// Brings [label] into view, as it can be below the screen.
Future<void> scrollTo(WidgetTester tester, String label) async {
  final row = find.text(label);
  await tester.scrollUntilVisible(
    row,
    100,
    scrollable: find.byType(Scrollable).last,
  );
  // In the middle, so a short list does not move.
  await Scrollable.ensureVisible(tester.element(row), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> tapSetting(WidgetTester tester, String label) async {
  await scrollTo(tester, label);
  await tapAndSettle(tester, find.text(label));
}

// The text field over the tiles of the code.
final codeField = inside(CodeField, find.byType(TextField));

// Opens the log in page from Settings and fills it.
Future<void> openLogIn(WidgetTester tester, {String email = testEmail}) async {
  await tapSetting(tester, 'Log in');
  await fillLogIn(tester, email: email);
}

// The keyboard of a real phone is not there, so the fields get their text directly.
Future<void> fillLogIn(WidgetTester tester, {String email = testEmail}) async {
  await type(tester, field('Email'), email);
  await type(tester, field('Password'), testPassword);
}

// Opens the paywall from Settings, through the log in page, as a phone without Pro.
Future<void> openPaywall(WidgetTester tester) async {
  fakePhone.stored.remove('entitlement');
  // Settings has read the plan by now.
  ProviderScope.containerOf(tester.element(find.byType(NudgeApp)))
      .invalidate(entitlementProvider);
  await tapSetting(tester, 'Log in');
  await tapAndSettle(tester, find.textContaining('Sign up'));
}

// Opens the sign up page from the paywall.
Future<void> openSignUp(WidgetTester tester) async {
  await openPaywall(tester);
  await tapAndSettle(tester, find.text('Continue'));
}

Future<void> fillSignUp(WidgetTester tester) async {
  await openSignUp(tester);
  await type(tester, field('Name'), testName);
  await type(tester, field('Email'), testEmail);
  await type(tester, field('Password'), testPassword);
}

final submitButton = find.byType(FilledButton);

// Taps the button of the page.
Future<void> submit(WidgetTester tester) async {
  await tester.ensureVisible(submitButton);
  await tester.pumpAndSettle();
  await tapAndSettle(tester, submitButton);
}

// Sends a leaked password, reads the warning, and keeps the password.
Future<void> submitLeaked(WidgetTester tester) async {
  fakeServer.refusesLeaked = true;
  await submit(tester);
  await tapAndSettle(tester, find.text('Use it anyway'));
  fakeServer.refusesLeaked = false;
}

// The same as [submit] while the server does not answer yet. The button turns until then, so the page never settles.
Future<void> submitAndWait(WidgetTester tester) async {
  await tester.ensureVisible(submitButton);
  await tester.pumpAndSettle();
  await tester.tap(submitButton);
  await pumpFrames(tester);
}

// Draws one second, and lets the database answer. For a page whose button still turns, also behind a dialog.
Future<void> pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 10; frame++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
