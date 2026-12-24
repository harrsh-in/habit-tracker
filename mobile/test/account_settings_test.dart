import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/save_or_tell.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';

void main() {
  double top(WidgetTester tester, String label) =>
      tester.getTopLeft(find.text(label)).dy;

  testWidgets('log in is the first entry, and leads to all the rest', (
    tester,
  ) async {
    await pumpAccount(tester);
    expect(top(tester, 'Log in'), lessThan(top(tester, 'Categories')));
    expect(find.textContaining('Sign up'), findsNothing);
    expect(find.text('Account details'), findsNothing);
  });

  testWidgets('log out is last, works offline and tells the server', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    expect(top(tester, 'Account details'), lessThan(top(tester, 'Categories')));
    expect(find.text('Log in'), findsNothing);
    fakeServer.isReachable = false;
    await scrollTo(tester, 'Log out');
    expect(top(tester, 'Log out'), greaterThan(top(tester, 'Version')));
    await tapSetting(tester, 'Log out');

    expect(find.text('Log out'), findsNothing);
    container.invalidate(accountProvider);
    expect(await container.read(accountProvider.future), isNull);
    expect(fakeServer.log, ['/sign-out {}']);
    expect(fakeServer.requests.single.headers['authorization'], testBearer);
  });

  testWidgets('a log out the phone cannot keep says so', (tester) async {
    await pumpAccount(tester, isLoggedIn: true);
    fakePhone.canStore = false;
    await tapSetting(tester, 'Log out');
    expect(find.text(saveFailedMessage), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(fakeServer.requests, isEmpty);
  });
}
