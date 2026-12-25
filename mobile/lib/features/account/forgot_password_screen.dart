import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/features/account/code_note.dart';
import 'package:nudge/features/account/email_field.dart';
import 'package:nudge/features/account/password_field.dart';
import 'package:nudge/features/account/submit_button.dart';

// Two steps on one page: the email, then the code from it with the new password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({this.email, super.key});

  // What was typed on the login page.
  final String? email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with AccountRequest<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  var _isCodeSent = false;
  var _isNewCodeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _typedEmail => _email.text.trim();

  Future<void> _sendCode() => sendChecked((api, check) async {
    await api.sendResetCode(email: _typedEmail, check: check);
    _code.clear();
    _isNewCodeSent = _isCodeSent;
    _isCodeSent = true;
  });

  Future<void> _change({bool acceptsLeak = false}) =>
      sendChecked((api, check) async {
        await api.resetPassword(
          email: _typedEmail,
          code: _code.text,
          password: _password.text,
          check: check,
          acceptsLeak: acceptsLeak,
        );
        logEvent(UsageEvent.passwordReset);
        if (!mounted) return;
        tell(
          ScaffoldMessenger.of(context),
          'Password changed. Log in with the new one.',
        );
        close();
      }, onLeakAccepted: () => _change(acceptsLeak: true));

  List<String?> get _problems => _isCodeSent
      ? [codeProblem(_code.text), passwordProblem(_password.text)]
      : [emailProblem(_typedEmail)];

  void _submit() => submit(_problems, _isCodeSent ? _change : _sendCode);

  @override
  Widget build(BuildContext context) => _isCodeSent
      ? AccountPage(
          title: 'Set a new password',
          // Never says whether the email is known (user choice).
          note: 'If $_typedEmail has an account, a code is on its way to it.',
          isSending: isSending,
          children: [
            CodeField(
              controller: _code,
              onChanged: (_) => edited(),
              problem: shown(_problems).first,
            ),
            CodeNote(isNewSent: _isNewCodeSent, onNew: _sendCode),
            PasswordField(
              controller: _password,
              onChanged: (_) => edited(),
              problem: shown(_problems).last,
              label: 'New password',
              isNew: true,
              showsRules: true,
              onSubmitted: _submit,
            ),
            SubmitButton(
              label: 'Change password',
              onTap: _submit,
              isSending: isSending,
              error: error,
              onToken: onToken,
            ),
          ],
        )
      : AccountPage(
          title: 'Reset password',
          note: 'We email you a code to set a new password.',
          isSending: isSending,
          children: [
            EmailField(
              controller: _email,
              onChanged: (_) => edited(),
              problem: shown(_problems).single,
              onSubmitted: _submit,
            ),
            SubmitButton(
              label: 'Send code',
              onTap: _submit,
              isSending: isSending,
              error: error,
              onToken: onToken,
            ),
          ],
        );
}
