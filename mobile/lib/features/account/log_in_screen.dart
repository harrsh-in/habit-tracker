import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/quiet_button.dart';
import 'package:nudge/features/account/account_field.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/page_switch.dart';
import 'package:nudge/features/account/password_field.dart';
import 'package:nudge/features/account/start_login.dart';
import 'package:nudge/features/account/submit_button.dart';

class LogInScreen extends ConsumerStatefulWidget {
  const LogInScreen({super.key});

  @override
  ConsumerState<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends ConsumerState<LogInScreen>
    with AccountRequest<LogInScreen> {
  late final _email = newController();
  late final _password = newController();

  String get _typedEmail => _email.text.trim();

  Future<void> _logIn() => sendChecked((api, check) async {
    final Account account;
    try {
      account = await api.logIn(
        email: _typedEmail,
        password: _password.text,
        check: check,
      );
    } on AuthFailure catch (failure) {
      if (failure != AuthFailure.emailNotVerified) rethrow;
      // The server has sent a new code by now.
      return openVerifyEmail(_typedEmail);
    }
    if (!mounted || !await startLogin(context, ref, account)) return;
    logEvent(UsageEvent.loggedIn);
    closeToStart();
  });

  // Sign up opens only from the paywall (user choice): back to the one below, else to a new one.
  void _openPaywall() {
    final router = GoRouter.of(context);
    var isBelow = false;
    Navigator.popUntil(context, (route) {
      isBelow = route.settings.name == AppRoute.paywall.name;
      return isBelow || route.isFirst;
    });
    if (!isBelow) router.pushNamed(AppRoute.paywall.name);
  }

  List<String?> get _problems => [
    emailProblem(_typedEmail),
    passwordProblem(_password.text),
  ];

  void _submit() => submit(_problems, _logIn);

  @override
  Widget build(BuildContext context) {
    final [emailIssue, passwordIssue] = shown(_problems);
    return AccountPage(
      title: 'Log in',
      note: 'Enter your email and password.',
      isSending: isSending,
      footer: PageSwitch(
        question: 'No account yet?',
        label: 'Sign up',
        onTap: _openPaywall,
      ),
      children: [
        AccountField.email(
          controller: _email,
          onChanged: (_) => edited(),
          problem: emailIssue,
        ),
        PasswordField(
          controller: _password,
          onChanged: (_) => edited(),
          problem: passwordIssue,
          onSubmitted: _submit,
        ),
        SubmitButton(label: 'Log in', onTap: _submit, state: sendState),
        QuietButton(
          'Forgot your password?',
          onPressed: () => context.pushNamed(
            AppRoute.forgotPassword.name,
            extra: _typedEmail,
          ),
        ),
      ],
    );
  }
}
