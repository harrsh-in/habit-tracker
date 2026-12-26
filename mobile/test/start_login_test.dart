import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/features/account/log_in_screen.dart';

import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart'
    show loadDatabase, sidewaysPhone, tapAndLoad, useLargeText;

const _question = 'This phone already has data';

void main() {
  Future<void> logIn(WidgetTester tester) async {
    await openLogIn(tester);
    fakeServer.answers['/sign-in/email'] = loggedInAnswer;
    await submitAndWait(tester);
  }

  testWidgets('a phone with no data logs in with no question and syncs', (
    tester,
  ) async {
    final container = await pumpAccount(tester, syncs: true);
    await logIn(tester);
    expect(find.text(_question), findsNothing);
    expect(container.read(accountProvider).value?.email, testEmail);
    expect(fakeServer.sync.rows('categories'), hasLength(14));
  });

  for (final (button, itemsLeft) in [
    ('Add to account', 1),
    ('Delete from phone', 0),
  ]) {
    testWidgets('$button leaves $itemsLeft items on the phone', (tester) async {
      final container = await pumpAccount(tester, syncs: true);
      await addHabit(tester);
      await logIn(tester);
      expect(find.text(_question), findsOneWidget);
      expect(container.read(accountProvider).value, isNull);
      await tester.ensureVisible(find.text(button));
      await pumpFrames(tester);
      await tapAndLoad(tester, find.text(button));
      expect(container.read(accountProvider).value?.email, testEmail);
      expect(find.byType(LogInScreen), findsNothing);
      expect(await countItems(tester), itemsLeft);
      expect(fakeServer.sync.rows('actions'), hasLength(itemsLeft));
    });
  }

  for (final size in [const Size(360, 640), sidewaysPhone]) {
    testWidgets('the question fits large text on $size', (tester) async {
      await pumpAccount(tester);
      await addHabit(tester);
      await logIn(tester);
      useLargeText(tester, size: size);
      await pumpFrames(tester);
      await tester.ensureVisible(find.text('Delete from phone'));
      await pumpFrames(tester);
      expect(tester.takeException(), isNull);
    });
  }

  // There is nothing to choose, as nothing comes from the account (user choice). A plan that cannot be read deletes nothing either.
  for (final (name, answer) in [
    ('without Pro', planAnswer(null)),
    ('with a plan that cannot be read', Response('', 500)),
  ]) {
    testWidgets('a login $name asks nothing and keeps the data', (
      tester,
    ) async {
      final container = await pumpAccount(tester);
      await addHabit(tester);
      fakeServer.answers[planPath] = answer;
      await logIn(tester);
      expect(find.text(_question), findsNothing);
      expect(container.read(accountProvider).value?.email, testEmail);
      expect(await countItems(tester), 1);
    });
  }

  testWidgets('closing the question ends the login', (tester) async {
    final container = await pumpAccount(tester);
    await addHabit(tester);
    await logIn(tester);
    await tester.tapAt(const Offset(5, 5));
    await loadDatabase(tester);
    expect(find.byType(LogInScreen), findsOneWidget);
    expect(container.read(accountProvider).value, isNull);
    expect(fakeServer.log.last, '/sign-out {}');
    expect(await countItems(tester), 1);
  });

  for (final (owner, isAsked) in [(testAccount.userId, false), ('x', true)]) {
    testWidgets('data of the account $owner asks: $isAsked', (tester) async {
      await pumpAccount(tester);
      await addHabit(tester);
      await tester.runAsync(() => claimData(accountDatabase, owner));
      await logIn(tester);
      expect(find.text(_question), isAsked ? findsOneWidget : findsNothing);
    });

    // A new account is empty, so only data of another account asks.
    testWidgets('a sign-up with data of $owner asks: $isAsked', (tester) async {
      await pumpAccount(tester);
      await addHabit(tester);
      if (isAsked) {
        await tester.runAsync(() => claimData(accountDatabase, owner));
      }
      fakeServer.answers['/sign-in/email'] = refusal('EMAIL_NOT_VERIFIED', 403);
      await openLogIn(tester);
      await submit(tester);
      fakeServer.answers['/email-otp/verify-email'] = loggedInAnswer;
      await tester.enterText(codeField, '123456');
      await pumpFrames(tester);
      expect(find.text(_question), isAsked ? findsOneWidget : findsNothing);
    });
  }
}
