import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/features/account/turnstile_box.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show tapAndSettle;

Uri _page(Brightness brightness) => Uri.parse(
  'https://api-nudge.harrsh.com/turnstile?theme=${brightness.name}',
);
final _box = find.byType(TurnstileBox);
final _failure = find.textContaining('Could not load the security check.');

void main() {
  // Opens the log in page and fills it. The check waits for the test.
  Future<void> openLogIn(WidgetTester tester) async {
    fakeWebView.answer = null;
    await tapSetting(tester, 'Log in');
    await type(tester, field('Email'), testEmail);
    await type(tester, field('Password'), testPassword);
  }

  Future<void> pass(WidgetTester tester) async {
    fakeWebView.send('{"token":"passed"}');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the button shows only after the check, and again after a new one',
    (tester) async {
      await pumpAccount(tester);
      await openLogIn(tester);
      expect(_box, findsOneWidget);
      expect(submitButton, findsNothing);
      expect(fakeWebView.opened, [_page(Brightness.light)]);

      await pass(tester);
      expect(_box, findsNothing);
      fakeServer.answers['/sign-in/email'] = refusal(
        'INVALID_EMAIL_OR_PASSWORD',
        401,
      );
      await submit(tester);
      // The token is used up.
      expect(_box, findsOneWidget);
      expect(submitButton, findsNothing);
      expect(fakeWebView.opened, hasLength(2));
    },
  );

  testWidgets('a check that gets too old is made again', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    await pass(tester);
    await tester.pump(checkLifetime);
    await tester.pumpAndSettle();
    expect(_box, findsOneWidget);
    // An answer of the box that is gone changes nothing.
    await pass(tester);
    expect(submitButton, findsOneWidget);
  });

  testWidgets('Done before the check waits for it, unless a field changes', (
    tester,
  ) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    Future<void> tapDone() async {
      await tester.showKeyboard(field('Password'));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tapDone();
    await type(tester, field('Password'), '$testPassword-2');
    await pass(tester);
    expect(fakeServer.requests, isEmpty);

    await tester.pump(checkLifetime);
    await tester.pumpAndSettle();
    fakeServer.answers['/sign-in/email'] = loggedInAnswer;
    await tapDone();
    expect(fakeServer.requests, isEmpty);
    await pass(tester);
    expect(fakeServer.requests, hasLength(1));
  });

  testWidgets('the check has the theme of the app', (tester) async {
    final container = await pumpAccount(tester);
    await container.read(themeModeProvider.notifier).select(ThemeMode.dark);
    await tester.pumpAndSettle();
    await openLogIn(tester);
    await container.read(themeModeProvider.notifier).select(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(fakeWebView.opened, [
      _page(Brightness.dark),
      _page(Brightness.light),
    ]);
  });

  testWidgets('only the page itself can open in the check', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    for (final (isMainFrame, decision) in [
      (true, NavigationDecision.prevent),
      (false, NavigationDecision.navigate),
    ]) {
      expect(
        await fakeWebView.onNavigationRequest(
          NavigationRequest(
            url: 'https://example.com',
            isMainFrame: isMainFrame,
          ),
        ),
        decision,
      );
    }
  });

  void failLoad({required bool isForMainFrame}) =>
      fakeWebView.onWebResourceError(
        WebResourceError(
          errorCode: -2,
          description: '',
          isForMainFrame: isForMainFrame,
        ),
      );
  void failHttp(Uri address) => fakeWebView.onHttpError(
    HttpResponseError(request: WebResourceRequest(uri: address)),
  );

  for (final (name, fail) in [
    ('an error of Cloudflare', () => fakeWebView.send('{"error":"110200"}')),
    ('no internet', () => failLoad(isForMainFrame: true)),
    ('an error of the server', () => failHttp(_page(Brightness.light))),
  ]) {
    testWidgets('$name says so, and can be tried again', (tester) async {
      await pumpAccount(tester);
      await openLogIn(tester);
      // Parts of the page can fail while the check still works.
      failLoad(isForMainFrame: false);
      failHttp(Uri.parse('https://challenges.cloudflare.com'));
      await tester.pumpAndSettle();
      expect(_failure, findsNothing);

      fail();
      await tester.pumpAndSettle();
      expect(_failure, findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Log in'), findsNothing);

      await tester.ensureVisible(find.text('Try again'));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('Try again'));
      expect(_failure, findsNothing);
      await pass(tester);
      expect(submitButton, findsOneWidget);
    });
  }

  testWidgets('a check that never loads fails, one that shows can wait', (
    tester,
  ) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    expect(find.text('Security check ...'), findsOneWidget);
    fakeWebView.send('{"isReady":true}');
    await tester.pump(requestTimeout);
    await tester.pumpAndSettle();
    expect(_failure, findsNothing);

    await tapAndSettle(tester, find.byType(BackButton));
    await openLogIn(tester);
    await tester.pump(requestTimeout);
    await tester.pumpAndSettle();
    expect(_failure, findsOneWidget);
  });

  testWidgets('a late answer to a closed page changes nothing', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    await tapAndSettle(tester, find.byType(BackButton));
    fakeWebView.send('{"token":"late"}');
    failLoad(isForMainFrame: true);
    await tester.pumpAndSettle();
    expect(fakeServer.requests, isEmpty);
  });
}
