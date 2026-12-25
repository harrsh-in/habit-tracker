import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/features/account/forgot_password_screen.dart';
import 'package:nudge/features/account/log_in_screen.dart';
import 'package:nudge/features/account/sign_up_screen.dart';
import 'package:nudge/features/account/verify_email_screen.dart';
import 'package:nudge/features/alarm/alarm_screen.dart';
import 'package:nudge/features/settings/settings_screen.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'fake_phone.dart';
import 'fake_server.dart';
import 'habit_fixtures.dart';
import 'pump_account.dart';
import 'pump_today.dart' show sidewaysPhone, tapAndSettle, useLargeText;

const _logInPath = '/sign-in/email';
const _signUpPath = '/sign-up/email';
const _verifyPath = '/email-otp/verify-email';

final _code = find.descendant(
  of: find.byType(CodeField),
  matching: find.byType(TextField),
);

bool _isSave(MethodCall call) =>
    call.method == 'TextInput.finishAutofillContext' && call.arguments == true;

void main() {
  // The keyboard of a real phone is not there, so the fields get their text directly.
  Future<void> openLogIn(WidgetTester tester) async {
    await tapSetting(tester, 'Log in');
    await type(tester, field('Email'), ' $testEmail ');
    await type(tester, field('Password'), testPassword);
  }

  testWidgets('a sign-up says what is missing, then verifies and logs in', (
    tester,
  ) async {
    UrlLauncherPlatform.instance = FakeBrowser();
    final container = await pumpAccount(tester);
    await tapSetting(tester, 'Log in');
    await tapAndSettle(tester, find.textContaining('Sign up'));
    expect(find.textContaining('erased from our server'), findsOneWidget);
    expect(find.text('Enter your name.'), findsNothing);

    for (final (label, text, problem) in [
      ('Name', testName, 'Enter your name.'),
      ('Email', testEmail, 'Enter your email.'),
    ]) {
      await submit(tester);
      expect(find.text(problem), findsOneWidget);
      await type(tester, field(label), text);
      expect(find.text(problem), findsNothing);
    }
    // The rules for the password are always there, and each gets its check.
    await type(tester, field('Password'), 'weak-password');
    await submit(tester);
    expect(find.byIcon(Icons.close), findsNWidgets(2));
    expect(find.byIcon(Icons.check), findsNWidgets(3));
    await type(tester, field('Password'), testPassword);
    expect(find.byIcon(Icons.check), findsNWidgets(5));
    expect(fakeServer.requests, isEmpty);
    await tester.ensureVisible(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Privacy policy'));
    await submit(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.textContaining(testEmail), findsOneWidget);

    fakeServer.answers[_verifyPath] = refusal('INVALID_OTP');
    await submit(tester);
    expect(find.text('Enter the 6 digits.'), findsOneWidget);
    // The last digit sends the code.
    await type(tester, _code, '12 34-56 7');
    expect(find.text(AuthFailure.wrongCode.message), findsOneWidget);
    await tapAndSettle(tester, find.text('Send a new code'));
    expect(find.textContaining('New code sent.'), findsOneWidget);

    fakeServer.answers[_verifyPath] = loggedInAnswer;
    await type(tester, _code, '123456');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Account details'), findsOneWidget);
    // What the next start of the app reads.
    container.invalidate(accountProvider);
    expect((await container.read(accountProvider.future))?.name, testName);

    const verify = '$_verifyPath {"email":"$testEmail","otp":"123456"}';
    expect(fakeServer.log, [
      '$_signUpPath {"name":"$testName","email":"$testEmail","password":"$testPassword"}',
      verify,
      '/email-otp/send-verification-otp {"email":"$testEmail","type":"email-verification"}',
      verify,
    ]);
    for (final request in fakeServer.requests) {
      expect(request.headers['x-captcha-response'], 'passed');
      // The server refuses a cookie without an `Origin`.
      expect(request.headers.keys, isNot(contains('cookie')));
    }
  });

  testWidgets('only the email field gets suggestions, for its own keyboard', (
    tester,
  ) async {
    await pumpAccount(tester);
    await tapSetting(tester, 'Log in');
    for (final (label, keyboard, hasSuggestions) in [
      ('Email', TextInputType.emailAddress, true),
      ('Password', TextInputType.visiblePassword, false),
    ]) {
      final TextField(:keyboardType, :enableSuggestions) = tester.widget(
        field(label),
      );
      expect((keyboardType, enableSuggestions), (keyboard, hasSuggestions));
    }
  });

  testWidgets('a wrong password stays on the page, the right one logs in', (
    tester,
  ) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    // The rules of a sign-up count here too.
    await type(tester, field('Password'), 'weak-password');
    await submit(tester);
    expect(find.textContaining('Check your password.'), findsOneWidget);
    expect(fakeServer.requests, isEmpty);
    await type(tester, field('Password'), testPassword);
    fakeServer.answers[_logInPath] = refusal('INVALID_EMAIL_OR_PASSWORD', 401);
    await submit(tester);
    expect(find.text(AuthFailure.wrongLogin.message), findsOneWidget);
    // A password manager offers to save only a login that works.
    expect(tester.testTextInput.log.where(_isSave), isEmpty);

    // Done on the keyboard does the same as the button.
    fakeServer.answers[_logInPath] = loggedInAnswer;
    await tester.showKeyboard(field('Password'));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.log.where(_isSave), hasLength(1));
    expect(find.byType(LogInScreen), findsNothing);
    expect(find.text('Account details'), findsOneWidget);
    expect(
      fakeServer.log.last,
      '$_logInPath {"email":"$testEmail","password":"$testPassword"}',
    );
  });

  testWidgets('a login before the email is verified asks for the code', (
    tester,
  ) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    fakeServer.answers[_logInPath] = refusal('EMAIL_NOT_VERIFIED', 403);
    await submit(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(LogInScreen), findsOneWidget);
  });

  testWidgets('a leaked password is only a warning on a sign-up', (
    tester,
  ) async {
    await pumpAccount(tester);
    await tapSetting(tester, 'Log in');
    await tapAndSettle(tester, find.textContaining('Sign up'));
    await type(tester, field('Name'), testName);
    await type(tester, field('Email'), testEmail);
    await type(tester, field('Password'), testPassword);
    fakeServer.refusesLeaked = true;
    await submit(tester);
    await tapAndSettle(tester, find.text('Choose another'));
    expect(find.byType(SignUpScreen), findsOneWidget);
    expect(find.text(AuthFailure.leakedPassword.message), findsOneWidget);
    expect(fakeServer.requests, hasLength(1));

    await submitLeaked(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  });

  testWidgets('a leaked password is only a warning on a reset', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    await tapAndSettle(tester, find.text('Forgot your password?'));
    await submit(tester);
    await type(tester, _code, '123456');
    await type(tester, field('New password'), testPassword);
    await submitLeaked(tester);
    expect(find.textContaining('Password changed.'), findsOneWidget);
  });

  testWidgets('sign-up opens from the login page and leads back to it', (
    tester,
  ) async {
    await pumpAccount(tester);
    await tapSetting(tester, 'Log in');
    await tapAndSettle(tester, find.textContaining('Sign up'));
    expect(find.byType(SignUpScreen), findsOneWidget);
    await tester.ensureVisible(find.textContaining('Have an account?'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.textContaining('Have an account?'));
    expect(find.byType(SignUpScreen), findsNothing);
    expect(find.byType(LogInScreen), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a forgotten password is changed with a code', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    await tapAndSettle(tester, find.text('Forgot your password?'));
    // The email comes along from the login page, and can be changed.
    await type(tester, field('Email'), 'asha');
    await submit(tester);
    expect(find.text('Check your email address.'), findsOneWidget);
    await type(tester, field('Email'), testEmail);
    await submit(tester);
    expect(find.textContaining('If $testEmail has an account'), findsOneWidget);
    await tapAndSettle(tester, find.text('Send a new code'));
    expect(find.textContaining('New code sent.'), findsOneWidget);

    await type(tester, _code, '123456');
    await type(tester, field('New password'), 'Second-password-2');
    await submit(tester);

    expect(find.byType(ForgotPasswordScreen), findsNothing);
    expect(find.textContaining('Password changed.'), findsOneWidget);
    expect(find.byType(LogInScreen), findsOneWidget);
    const sendCode = '/email-otp/request-password-reset {"email":"$testEmail"}';
    expect(fakeServer.log, [
      sendCode,
      sendCode,
      '/email-otp/reset-password {"email":"$testEmail","otp":"123456","password":"Second-password-2"}',
    ]);
  });

  testWidgets('the tabs and the account pages say when there is no internet', (
    tester,
  ) async {
    await pumpAccount(tester);
    final line = find.textContaining('No internet.');
    expect(line, findsNothing);

    await fakePhone.setOnline(isOnline: false);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(line).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(NavigationBar)).dy),
    );
    await tapSetting(tester, 'Log in');
    expect(line, findsOneWidget);

    await fakePhone.setOnline(isOnline: true);
    await tester.pumpAndSettle();
    expect(line, findsNothing);
  });

  testWidgets('back and the button wait for the answer', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    final answer = Completer<void>();
    fakeServer
      ..delay = answer.future
      ..isReachable = false;
    await submitAndWait(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LogInScreen), findsOneWidget);

    answer.complete();
    await tester.pumpAndSettle();
    expect(find.text(AuthFailure.offline.message), findsOneWidget);
    expect(find.text('Log in'), findsNWidgets(2));
  });

  testWidgets('a login never closes an alarm that opened over it', (
    tester,
  ) async {
    final container = await pumpAccount(tester);
    await openLogIn(tester);
    final answer = Completer<void>();
    fakeServer
      ..delay = answer.future
      ..answers[_logInPath] = loggedInAnswer;
    await submitAndWait(tester);
    unawaited(
      container
          .read(routerProvider)
          .pushNamed(
            AppRoute.alarm.name,
            extra: AppNotification(
              channel: NotificationChannel.alarm,
              day: testToday,
              time: testToday,
              title: 'Read',
              body: '',
              actionId: 'h',
            ),
          ),
    );
    await tester.pump(const Duration(seconds: 1));
    answer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AlarmScreen), findsOneWidget);
    expect(container.read(accountProvider).value?.email, testEmail);
  });

  testWidgets('a login the phone cannot keep says so', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    fakeServer.answers[_logInPath] = loggedInAnswer;
    fakePhone.canStore = false;
    await submit(tester);
    expect(find.text(saveFailedMessage), findsOneWidget);
  });

  testWidgets('the password shows on request', (tester) async {
    await pumpAccount(tester);
    await openLogIn(tester);
    bool isHidden() =>
        tester.widget<TextField>(find.byType(TextField).last).obscureText;
    expect(isHidden(), isTrue);
    await tapAndSettle(tester, find.byTooltip('Show password'));
    expect(isHidden(), isFalse);
    await tapAndSettle(tester, find.byTooltip('Hide password'));
    expect(isHidden(), isTrue);
  });

  testWidgets('screen readers get the name of a filled field', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpAccount(tester);
    await openLogIn(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Password')),
      isSemantics(label: 'Password', isTextField: true),
    );
    await tapAndSettle(tester, find.text('Forgot your password?'));
    await submit(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('6-digit code')),
      isSemantics(label: '6-digit code', isTextField: true),
    );
    semantics.dispose();
  });

  for (final size in [const Size(360, 640), sidewaysPhone]) {
    testWidgets('every page fits large text on $size', (tester) async {
      final router = (await pumpAccount(tester)).read(routerProvider);
      await fakePhone.setOnline(isOnline: false);
      router.goNamed(AppRoute.logIn.name);
      await tester.pumpAndSettle();
      useLargeText(tester, size: size);
      for (final route in [
        AppRoute.signUp,
        AppRoute.verifyEmail,
        AppRoute.forgotPassword,
      ]) {
        router.goNamed(route.name, extra: testEmail);
        await tester.pumpAndSettle();
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
      }
      expect(find.text('Send code'), findsOneWidget);
    });
  }
}
