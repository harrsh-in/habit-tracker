import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show tapAndSettle;

final _page = Uri.parse('https://api-nudge.harrsh.com/turnstile');
final _failure = find.textContaining('Could not load the check.');

void main() {
  // Opens the sheet from the page for a forgotten password. The check waits for the test.
  Future<void> openSheet(WidgetTester tester) async {
    await pumpAccount(tester);
    fakeWebView.answer = null;
    await tapSetting(tester, 'Log in');
    await tapAndSettle(tester, find.text('Forgot your password?'));
    await type(tester, field('Email'), testEmail);
    await submit(tester);
  }

  testWidgets('a closed check sends nothing, and its late token is dropped', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.tap(find.text('CLOSE'));
    fakeWebView.send('{"token":"late"}');
    await tester.pumpAndSettle();
    fakeWebView.send('{"token":"later"}');
    expect(find.text('Reset password'), findsOneWidget);
    expect(fakeServer.requests, isEmpty);
  });

  testWidgets('only the page itself can open in the check', (tester) async {
    await openSheet(tester);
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
    ('an error of the server', () => failHttp(_page)),
  ]) {
    testWidgets('$name says so', (tester) async {
      await openSheet(tester);
      // Parts of the page can fail while the check still works.
      failLoad(isForMainFrame: false);
      failHttp(Uri.parse('https://challenges.cloudflare.com'));
      await tester.pumpAndSettle();
      expect(_failure, findsNothing);

      fail();
      await tester.pumpAndSettle();
      expect(_failure, findsOneWidget);
    });
  }
}
