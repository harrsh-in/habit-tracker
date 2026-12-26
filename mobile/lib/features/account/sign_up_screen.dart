import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/quiet_button.dart';
import 'package:nudge/features/account/account_field.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/page_switch.dart';
import 'package:nudge/features/account/password_field.dart';
import 'package:nudge/features/account/submit_button.dart';

// Opens only from the paywall (user choice).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({required this.priceLine, super.key});

  // The plan the user picked, with its price.
  final String priceLine;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen>
    with AccountRequest<SignUpScreen> {
  late final _name = newController();
  late final _email = newController();
  late final _password = newController();

  String get _typedName => _name.text.trim();
  String get _typedEmail => _email.text.trim();

  Future<void> _signUp({bool acceptsLeak = false}) =>
      sendChecked((api, check) async {
        await api.signUp(
          name: _typedName,
          email: _typedEmail,
          password: _password.text,
          check: check,
          acceptsLeak: acceptsLeak,
        );
        logEvent(UsageEvent.signedUp);
        openVerifyEmail(_typedEmail, replacesPage: true);
      }, onLeakAccepted: () => _signUp(acceptsLeak: true));

  List<String?> get _problems => [
    nameProblem(_typedName),
    emailProblem(_typedEmail),
    passwordProblem(_password.text),
  ];

  void _submit() => submit(_problems, _signUp);

  @override
  Widget build(BuildContext context) {
    final [nameIssue, emailIssue, passwordIssue] = shown(_problems);
    return AccountPage(
      title: 'Sign up',
      note: 'Enter your name, email and a password.',
      isSending: isSending,
      footer: PageSwitch(
        question: 'Have an account?',
        label: 'Log in',
        onTap: () => context.pushReplacementNamed(AppRoute.logIn.name),
      ),
      children: [
        AccountField.name(
          controller: _name,
          onChanged: (_) => edited(),
          problem: nameIssue,
        ),
        AccountField.email(
          controller: _email,
          onChanged: (_) => edited(),
          problem: emailIssue,
        ),
        PasswordField(
          controller: _password,
          onChanged: (_) => edited(),
          problem: passwordIssue,
          isNew: true,
          showsRules: true,
          onSubmitted: _submit,
        ),
        SubmitButton(label: 'Sign up', onTap: _submit, state: sendState),
        HintText(widget.priceLine, textAlign: TextAlign.center),
        const HintText(
          'Pay within 48 hours of signing up, or the account is deleted.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: space12),
        const HintText(
          'With Nudge Pro, a copy of your habits, tasks, notes and categories is kept on our server, also of the ones on this phone now. Without it, they stay on this phone. You can delete the account at any time in Settings. It is then erased from our server for good.',
          textAlign: TextAlign.center,
        ),
        QuietButton(
          privacyPolicyLabel,
          onPressed: () => openPrivacyPolicy(ScaffoldMessenger.of(context)),
        ),
      ],
    );
  }
}
