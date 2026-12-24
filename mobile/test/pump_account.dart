import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/features/account/account_field.dart';
import 'package:nudge/main.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'close_database.dart';
import 'fake_phone.dart';
import 'fake_server.dart';
import 'fake_web_view.dart';
import 'pump_today.dart' show loadDatabase, tapAndSettle;

late FakeServer fakeServer;
late FakeWebView fakeWebView;

// Opens the whole app on Settings, with a new server.
Future<ProviderContainer> pumpAccount(
  WidgetTester tester, {
  bool isLoggedIn = false,
}) async {
  if (isLoggedIn) {
    fakePhone.stored['account'] =
        '{"name":"$testName","email":"$testEmail","token":"$testToken"}';
  }
  fakeServer = FakeServer();
  WebViewPlatform.instance = fakeWebView = FakeWebView();
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(() => closeDatabase(tester, database));
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      authApiProvider.overrideWithValue(AuthApi(fakeServer.client)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NudgeApp()),
  );
  container.read(routerProvider).goNamed(AppRoute.settings.name);
  await loadDatabase(tester);
  return container;
}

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

Finder field(String label) => find.descendant(
  of: find.widgetWithText(AccountField, label),
  matching: find.byType(TextField),
);

// Types [text] and draws the result.
Future<void> type(WidgetTester tester, Finder finder, String text) async {
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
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
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
