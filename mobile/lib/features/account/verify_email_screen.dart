import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/features/account/code_note.dart';
import 'package:nudge/features/account/start_login.dart';
import 'package:nudge/features/account/submit_button.dart';

// The last step of a sign-up. The right code logs in.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({required this.email, super.key});

  final String email;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with AccountRequest<VerifyEmailScreen> {
  final _code = TextEditingController();
  var _isNewCodeSent = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() => sendChecked((api, check) async {
    final account = await api.verifyEmail(
      email: widget.email,
      code: _code.text,
      check: check,
    );
    if (!mounted || !await startLogin(context, ref, account, isNew: true)) {
      return;
    }
    logEvent(UsageEvent.emailVerified);
    closeToSettings();
  });

  Future<void> _sendCode() => sendChecked((api, check) async {
    await api.sendVerifyCode(email: widget.email, check: check);
    _code.clear();
    _isNewCodeSent = true;
  });

  void _submit() => submit([codeProblem(_code.text)], _verify);

  @override
  Widget build(BuildContext context) => AccountPage(
    title: 'Check your email',
    note: 'Enter the $codeLength-digit code we sent to ${widget.email}.',
    isSending: isSending,
    children: [
      CodeField(
        controller: _code,
        onChanged: (code) {
          edited();
          // Nothing is left to do after the last digit.
          if (code.length == codeLength) _submit();
        },
        problem: shown([codeProblem(_code.text)]).single,
      ),
      CodeNote(isNewSent: _isNewCodeSent, onNew: _sendCode),
      SubmitButton(
        label: 'Verify email',
        onTap: _submit,
        isSending: isSending,
        error: error,
        onToken: onToken,
      ),
    ],
  );
}
