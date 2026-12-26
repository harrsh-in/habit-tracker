import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase, tapAndLoad;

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

  const lost = 'Log out and lose changes?';

  // Taps the row, and waits for the last sync.
  Future<void> askLogOut(WidgetTester tester) async {
    await scrollTo(tester, 'Log out');
    await tapAndLoad(tester, find.text('Log out'));
  }

  Future<void> confirm(WidgetTester tester) => tapAndLoad(
    tester,
    find.descendant(
      of: find.byType(DialogFrame),
      matching: find.text('Log out'),
    ),
  );

  testWidgets('a log out sends what is left, asks, then erases the phone', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true);
    await addHabit(tester);
    await askLogOut(tester);
    expect(find.text('Log out?'), findsOneWidget);
    expect(find.textContaining('stay in your account'), findsOneWidget);
    expect(find.textContaining('you need Nudge Pro'), findsOneWidget);
    expect(fakeServer.sync.rows('actions'), hasLength(1));
    await tapAndLoad(tester, find.text('Cancel'));
    expect(await countItems(tester), 1);

    // All is sent by now, so there is nothing to wait for.
    fakeServer.requests.clear();
    await askLogOut(tester);
    await confirm(tester);
    expect(await countItems(tester), 0);
    expect(fakeServer.log, ['/sign-out {}']);
    expect(find.text('Log out'), findsNothing);
  });

  testWidgets('a slow last sync shows, and asks only once', (tester) async {
    await pumpAccount(tester, isLoggedIn: true);
    final answer = Completer<void>();
    fakeServer.delay = answer.future;
    await askLogOut(tester);
    expect(find.text(syncingLabel), findsOneWidget);
    await tapAndLoad(tester, find.text('Log out'));
    answer.complete();
    await loadDatabase(tester);
    expect(find.text('Log out?'), findsOneWidget);
    expect(find.text(lost), findsNothing);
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
    await askLogOut(tester);
    expect(find.text(lost), findsOneWidget);
    expect(find.textContaining('you need Nudge Pro'), findsOneWidget);
    await confirm(tester);

    expect(find.text('Log out'), findsNothing);
    container.invalidate(accountProvider);
    expect(await container.read(accountProvider.future), isNull);
    expect(fakePhone.stored, isNot(contains('entitlement')));
    expect(fakeServer.log.last, '/sign-out {}');
    expect(fakeServer.requests.last.headers['authorization'], testBearer);
  });

  testWidgets('a log out the phone cannot keep says so', (tester) async {
    await pumpAccount(tester, isLoggedIn: true);
    fakePhone.canStore = false;
    await addHabit(tester);
    await askLogOut(tester);
    await confirm(tester);
    expect(find.text(saveFailedMessage), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(await countItems(tester), 1);
  });
}
