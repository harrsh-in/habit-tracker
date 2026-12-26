import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:nudge/core/app_update/update_checks.dart';
import 'package:nudge/features/app_update/force_update_screen.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase, resumeApp, tapAndSettle;

// The app of the tests is version 1.2.3.
Response _gate(String minimumVersion, {bool isEnabled = true}) => Response(
  jsonEncode({
    'minAndroidVersion': minimumVersion,
    'isForceUpdateEnabled': isEnabled,
  }),
  200,
);

// Opens the app, and lets it ask for the oldest version as it does at its start.
Future<ProviderContainer> _start(WidgetTester tester, Response answer) async {
  final container = await pumpAccount(tester);
  fakeServer.answers[appConfigPath] = answer;
  container.listen(updateChecksProvider, (_, _) {});
  await loadDatabase(tester);
  return container;
}

final _lock = find.byType(ForceUpdateScreen);

void main() {
  testWidgets('an older app is locked at its start, and back keeps it so', (
    tester,
  ) async {
    await _start(tester, _gate('1.2.4'));

    expect(_lock, findsOneWidget);
    expect(find.text('Log in').hitTestable(), findsNothing);
    expect(
      fakeServer.versionReads.single.headers,
      allOf(
        containsPair('x-app-version', '1.2.3'),
        containsPair('x-app-platform', 'android'),
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_lock, findsOneWidget);
  });

  for (final (name, answer) in [
    ('the oldest version allowed', _gate('1.2.3')),
    ('a check that is off', _gate('9.0.0', isEnabled: false)),
    ('an answer with no version', Response('{}', 200)),
    ('a broken answer', Response('<html>', 200)),
    ('a fault of the server', Response('', 500)),
  ]) {
    testWidgets('$name leaves the app open', (tester) async {
      await _start(tester, answer);

      expect(_lock, findsNothing);
    });
  }

  testWidgets('it asks again on the way back, to lock or to open', (
    tester,
  ) async {
    await _start(tester, _gate('1.2.4'));
    Future<void> comeBack() async {
      resumeApp(tester);
      await loadDatabase(tester);
    }

    // Offline it stays as it was, and an offline start is never locked.
    fakeServer.isReachable = false;
    await comeBack();
    expect(_lock, findsOneWidget);

    fakeServer
      ..isReachable = true
      ..answers[appConfigPath] = _gate('1.0.0');
    await comeBack();
    expect(_lock, findsNothing);

    fakeServer.answers[appConfigPath] = _gate('2.0.0');
    await comeBack();
    expect(_lock, findsOneWidget);
  });

  testWidgets('a request the server refuses as too old locks', (tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    fakeServer.answers['/sync/pull'] = refusal('FORCE_UPDATE_REQUIRED', 426);
    expect(_lock, findsNothing);

    await syncNow(tester, container);

    expect(_lock, findsOneWidget);
  });

  testWidgets('the button opens Google Play, or says where to go', (
    tester,
  ) async {
    final browser = FakeBrowser();
    UrlLauncherPlatform.instance = browser;
    await _start(tester, _gate('2.0.0'));

    await tapAndSettle(tester, find.text('Update'));
    expect(browser.opened, [
      'https://play.google.com/store/apps/details?id=com.harrsh.nudge',
    ]);

    browser.canOpen = false;
    await tapAndSettle(tester, find.text('Update'));
    expect(find.textContaining('Google Play did not open'), findsWidgets);
  });
}
