import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_link.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/email_field.dart';
import 'package:nudge/features/account/name_field.dart';
import 'package:nudge/features/account/page_switch.dart';
import 'package:nudge/features/account/password_field.dart';
import 'package:nudge/features/account/submit_button.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen>
    with AccountRequest<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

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
        onTap: () => Navigator.maybePop(context),
      ),
      children: [
        NameField(
          controller: _name,
          onChanged: (_) => edited(),
          problem: nameIssue,
        ),
        EmailField(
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
        SubmitButton(
          label: 'Sign up',
          onTap: _submit,
          isSending: isSending,
          error: error,
          onToken: onToken,
        ),
        Text(
          'With an account, a copy of your habits, tasks, notes and categories is kept on our server, also of the ones on this phone now. Without one, the app works too, and they stay on this phone. You can delete the account at any time in Settings. It is then erased from our server for good.',
          textAlign: TextAlign.center,
          style: hintStyle.copyWith(color: context.colors.muted),
        ),
        AccountLink(
          privacyPolicyLabel,
          alignment: Alignment.center,
          onTap: () => openPrivacyPolicy(ScaffoldMessenger.of(context)),
        ),
      ],
    );
  }
}
