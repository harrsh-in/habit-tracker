import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/features/account/account_screen.dart';
import 'package:nudge/features/account/log_in_screen.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show tapAndSettle;

void main() {
  final message = find.text(AuthFailure.blocked.message);

  testWidgets('a sync of a blocked account erases its data, unsent too', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await addHabit(tester);
    fakeServer.answers['/sync/pull'] = blockedAnswer();
    await syncNow(tester, container);

    expect(container.read(accountProvider).value, isNull);
    expect(await countItems(tester), 0);
    expect(fakePhone.stored, isNot(contains('entitlement')));
    expect(message, findsOneWidget);
  });

  for (final (owner, itemsLeft) in [(testAccount.userId, 0), ('x', 1)]) {
    testWidgets('a refused login leaves $itemsLeft items of $owner', (
      tester,
    ) async {
      await pumpAccount(tester);
      await addHabit(tester);
      await tester.runAsync(() => claimData(accountDatabase, owner));
      fakeServer.answers['/sign-in/email'] = blockedAnswer();
      await openLogIn(tester);
      await submit(tester);

      expect(await countItems(tester), itemsLeft);
      expect(message, findsOneWidget);
      expect(find.byType(LogInScreen), findsOneWidget);
    });
  }

  testWidgets('a block found under a dialog leaves no empty page', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await tapSetting(tester, 'Account details');
    await tapAndSettle(tester, find.text(testName));
    fakeServer.answers['/sync/pull'] = blockedAnswer();
    await syncNow(tester, container);
    await tapAndSettle(tester, find.text('Cancel'));

    expect(find.byType(AccountScreen), findsNothing);
    expect(message, findsOneWidget);
  });

  testWidgets('a change on an account page closes it and says why', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await tapSetting(tester, 'Account details');
    await tapAndSettle(tester, find.text(testName));
    await type(tester, field('Name'), 'Asha P');
    fakeServer.answers['/update-user'] = blockedAnswer();
    await tapAndSettle(tester, find.text('Save'));

    expect(container.read(accountProvider).value, isNull);
    expect(find.byType(AccountScreen), findsNothing);
    expect(message, findsOneWidget);
  });
}
