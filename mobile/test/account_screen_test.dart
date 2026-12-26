import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/features/account/account_screen.dart';
import 'package:nudge/features/account/change_email_screen.dart';
import 'package:nudge/features/settings/settings_screen.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart'
    show
        hideApp,
        inside,
        loadDatabase,
        sidewaysPhone,
        tapAndSettle,
        useLargeText;

const _deletePath = '/delete-user';
const _passwordPath = '/change-password';
const _newEmail = 'new@example.com';
const _newPassword = 'Second-password-2';
const _erased = 'Account erased from our server';

// Both the form on the page and the dialog over it have this field.
final _dialogPassword = inside(DialogFrame, find.byType(TextField));

// The answer to a password change.
final _newTokenAnswer = Response(
  '{}',
  200,
  headers: {'set-auth-token': 'new.token'},
);

void main() {
  Future<ProviderContainer> openDetails(WidgetTester tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await tapSetting(tester, 'Account details');
    return container;
  }

  Future<void> openDelete(WidgetTester tester) async {
    await tapSetting(tester, 'Delete account');
    expect(find.textContaining('for good'), findsOneWidget);
    expect(find.textContaining('stay on this phone'), findsOneWidget);
  }

  Future<void> fillNewPassword(WidgetTester tester) async {
    await type(tester, field('Current password'), testPassword);
    await type(tester, field('New password'), _newPassword);
    await type(tester, field('Confirm new password'), _newPassword);
  }

  Account? accountOf(ProviderContainer container) =>
      container.read(accountProvider).value;

  // The page is gone, and the account with it.
  void expectLoggedOut(ProviderContainer container) {
    expect(accountOf(container), isNull);
    expect(find.byType(DialogFrame), findsNothing);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  testWidgets('the name changes on its own', (tester) async {
    final container = await openDetails(tester);
    await tapAndSettle(tester, find.text(testName));
    await type(tester, field('Name'), ' ');
    await tapAndSettle(tester, find.text('Save'));
    expect(find.text('Enter your name.'), findsOneWidget);
    await type(tester, field('Name'), ' Asha P ');
    await tapAndSettle(tester, find.text('Save'));

    expect(find.byType(DialogFrame), findsNothing);
    expect(find.text('Asha P'), findsOneWidget);
    expect(fakeServer.log, ['/update-user {"name":"Asha P"}']);
    container.invalidate(accountProvider);
    expect((await container.read(accountProvider.future))?.name, 'Asha P');
  });

  testWidgets('the email changes with a code from the new one', (tester) async {
    await openDetails(tester);
    await tapAndSettle(tester, find.text(testEmail));
    await type(tester, field('New email'), 'new@example');
    await submit(tester);
    expect(find.text('Check your email address.'), findsOneWidget);
    await type(tester, field('New email'), testEmail.toUpperCase());
    expect(find.text('This is your email already.'), findsOneWidget);
    await type(tester, field('New email'), _newEmail);
    fakeServer.answers['/email-otp/request-email-change'] = refusal(
      'USER_ALREADY_EXISTS',
      422,
    );
    await submit(tester);
    expect(find.text(AuthFailure.emailTaken.message), findsOneWidget);

    fakeServer.answers.clear();
    await submit(tester);
    await tapAndSettle(tester, find.text('Send a new code'));
    expect(find.textContaining('New code sent.'), findsOneWidget);
    await type(tester, codeField, '123456');

    expect(find.byType(ChangeEmailScreen), findsNothing);
    expect(find.text(_newEmail), findsOneWidget);
    const sendCode =
        '/email-otp/request-email-change {"newEmail":"$_newEmail"}';
    expect(fakeServer.log, [
      sendCode,
      sendCode,
      sendCode,
      '/email-otp/change-email {"newEmail":"$_newEmail","otp":"123456"}',
    ]);
    for (final request in fakeServer.requests) {
      expect(request.headers['x-captcha-response'], 'passed');
      expect(request.headers['authorization'], testBearer);
    }
  });

  testWidgets('the password needs the current one and a repeat', (
    tester,
  ) async {
    final container = await openDetails(tester);
    for (final (label, text, problem) in [
      ('Current password', testPassword, 'Enter your password.'),
      ('New password', _newPassword, '8 to 128 characters'),
      ('Confirm new password', _newPassword, 'The new passwords do not match.'),
    ]) {
      await submit(tester);
      expect(find.text(problem), findsOneWidget);
      expect(fakeServer.requests, isEmpty);
      await type(tester, field(label), text);
    }
    fakeServer.answers[_passwordPath] = refusal('INVALID_PASSWORD');
    await submit(tester);
    expect(find.text(AuthFailure.wrongPassword.message), findsOneWidget);

    fakeServer.answers[_passwordPath] = _newTokenAnswer;
    await submit(tester);
    expect(find.textContaining('Password changed.'), findsOneWidget);
    expect(
      tester.widget<TextField>(field('Current password')).controller?.text,
      isEmpty,
    );
    // The server ended the old login.
    expect(accountOf(container)?.token, 'new.token');
    expect(
      fakeServer.log.last,
      '$_passwordPath {"currentPassword":"$testPassword","newPassword":"$_newPassword","revokeOtherSessions":true}',
    );
  });

  testWidgets('a leaked password is only a warning on a change', (
    tester,
  ) async {
    final container = await openDetails(tester);
    await fillNewPassword(tester);
    fakeServer.answers[_passwordPath] = _newTokenAnswer;
    await submitLeaked(tester);
    expect(accountOf(container)?.token, 'new.token');
  });

  testWidgets('a new password is kept also when the page is left', (
    tester,
  ) async {
    final container = await openDetails(tester);
    await fillNewPassword(tester);
    final answer = Completer<void>();
    fakeServer
      ..delay = answer.future
      ..answers[_passwordPath] = _newTokenAnswer;
    await submitAndWait(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));
    answer.complete();
    await tester.pumpAndSettle();
    expect(accountOf(container)?.token, 'new.token');
  });

  // The server ends the old login before the new one reaches the phone.
  for (final (name, path, ask) in [
    (
      'a sync',
      '/sync/pull',
      (ProviderContainer container) =>
          container.read(syncProvider.notifier).sync(),
    ),
    (
      'a read of the plan',
      planPath,
      (ProviderContainer container) =>
          container.read(entitlementProvider.notifier).refresh(),
    ),
  ]) {
    testWidgets('$name refused during a password change erases nothing', (
      tester,
    ) async {
      final container = await openDetails(tester);
      await syncNow(tester, container);
      await addHabit(tester);
      await fillNewPassword(tester);
      final answer = Completer<void>();
      fakeServer
        ..delay = answer.future
        ..answers[_passwordPath] = _newTokenAnswer;
      await submitAndWait(tester);
      fakeServer
        ..delay = Future.value()
        ..answers[path] = refusal('UNAUTHORIZED', 401);
      ask(container).ignore();
      await pumpFrames(tester);
      fakeServer.answers.remove(path);
      answer.complete();
      await loadDatabase(tester);

      expect(accountOf(container)?.token, 'new.token');
      expect(await countItems(tester), 1);
      expect(find.text(AuthFailure.loggedOut.message), findsNothing);
    });
  }

  testWidgets('a hidden app hands over only after a password change', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    await tapSetting(tester, 'Account details');
    final answer = Completer<void>();
    fakeServer.delay = answer.future;
    await addHabit(tester);
    await fillNewPassword(tester);
    await submitAndWait(tester);
    hideApp(tester);
    await pumpFrames(tester);
    expect(fakePhone.argumentsOf('registerOneOffTask'), isEmpty);

    fakeServer.isReachable = false;
    answer.complete();
    await loadDatabase(tester);
    expect(fakePhone.argumentsOf('registerOneOffTask'), ['sync']);
  });

  testWidgets('the account is deleted only with the right password', (
    tester,
  ) async {
    final container = await openDetails(tester);
    await openDelete(tester);
    // Without a password nothing is sent.
    await tapAndSettle(tester, find.text('Delete'));
    expect(fakeServer.requests, isEmpty);
    expect(find.text('Enter your password.'), findsOneWidget);

    await type(tester, _dialogPassword, testPassword);
    fakeServer.answers[_deletePath] = refusal('INVALID_PASSWORD');
    await tapAndSettle(tester, find.text('Delete'));
    expect(find.text(AuthFailure.wrongPassword.message), findsOneWidget);
    expect(accountOf(container), isNotNull);

    fakeServer.answers.clear();
    await tapAndSettle(tester, find.text('Delete'));
    expectLoggedOut(container);
    expect(fakePhone.stored, isNot(contains('entitlement')));
    expect(find.text(_erased), findsOneWidget);
    expect(fakeServer.log.last, '$_deletePath {"password":"$testPassword"}');
  });

  testWidgets('a deletion goes on after Cancel', (tester) async {
    final container = await openDetails(tester);
    await openDelete(tester);
    await type(tester, _dialogPassword, testPassword);
    final answer = Completer<void>();
    fakeServer.delay = answer.future;
    await tapAndSettle(tester, find.text('Delete'));
    await tapAndSettle(tester, find.text('Cancel'));

    answer.complete();
    await tester.pumpAndSettle();
    expectLoggedOut(container);
    expect(find.text(_erased), findsOneWidget);
  });

  testWidgets('an ended login logs out here too, and says so', (tester) async {
    final container = await openDetails(tester);
    await openDelete(tester);
    await type(tester, _dialogPassword, testPassword);
    fakeServer.answers[_deletePath] = refusal('UNAUTHORIZED', 401);
    await tapAndSettle(tester, find.text('Delete'));
    expectLoggedOut(container);
    expect(find.text(AuthFailure.loggedOut.message), findsOneWidget);
  });

  testWidgets('an account the phone cannot remove says so', (tester) async {
    await openDetails(tester);
    await openDelete(tester);
    await type(tester, _dialogPassword, testPassword);
    fakePhone.canStore = false;
    await tapAndSettle(tester, find.text('Delete'));
    expect(find.text(saveFailedMessage), findsOneWidget);
  });

  for (final size in [const Size(360, 640), sidewaysPhone]) {
    testWidgets('the page and its dialogs fit large text on $size', (
      tester,
    ) async {
      final container = await pumpAccount(tester, isLoggedIn: true);
      container.read(routerProvider).goNamed(AppRoute.account.name);
      await tester.pumpAndSettle();
      useLargeText(tester, size: size);
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text(testName));
      await tapAndSettle(tester, find.text('Cancel'));
      await openDelete(tester);
    });
  }
}
