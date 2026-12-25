import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/features/account/log_in_screen.dart';

import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart'
    show loadDatabase, sidewaysPhone, tapAndLoad, useLargeText;

const _question = 'This phone already has data';

void main() {
  Future<void> logIn(WidgetTester tester) async {
    await tapSetting(tester, 'Log in');
    await type(tester, field('Email'), testEmail);
    await type(tester, field('Password'), testPassword);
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
    expect(find.text('Up to date'), findsOneWidget);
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
      expect(find.text('Up to date'), findsOneWidget);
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
      await tapSetting(tester, 'Log in');
      await type(tester, field('Email'), testEmail);
      await type(tester, field('Password'), testPassword);
      await submit(tester);
      fakeServer.answers['/email-otp/verify-email'] = loggedInAnswer;
      await tester.enterText(
        find.descendant(
          of: find.byType(CodeField),
          matching: find.byType(TextField),
        ),
        '123456',
      );
      await pumpFrames(tester);
      expect(find.text(_question), isAsked ? findsOneWidget : findsNothing);
    });
  }
}
