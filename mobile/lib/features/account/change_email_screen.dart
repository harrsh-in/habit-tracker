import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/code_field.dart';
import 'package:nudge/features/account/code_note.dart';
import 'package:nudge/features/account/email_field.dart';
import 'package:nudge/features/account/submit_button.dart';

// Two steps on one page: the new email, then the code sent to it.
class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen(this.account, {super.key});

  final Account account;

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen>
    with AccountRequest<ChangeEmailScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  var _isCodeSent = false;
  var _isNewCodeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  // As the server keeps it.
  String get _typedEmail => _email.text.trim().toLowerCase();

  Future<void> _sendCode() => sendChecked((api, check) async {
    await api.sendNewEmailCode(
      widget.account,
      newEmail: _typedEmail,
      check: check,
    );
    _code.clear();
    _isNewCodeSent = _isCodeSent;
    _isCodeSent = true;
  });

  Future<void> _change() => sendChecked((api, check) async {
    final notifier = ref.read(accountProvider.notifier);
    await api.changeEmail(
      widget.account,
      newEmail: _typedEmail,
      code: _code.text,
      check: check,
    );
    await notifier.save(widget.account.copyWith(email: _typedEmail));
    logEvent(UsageEvent.emailChanged);
    close();
  });

  String? get _problem => _isCodeSent
      ? codeProblem(_code.text)
      : emailProblem(_typedEmail) ??
            (_typedEmail == widget.account.email
                ? 'This is your email already.'
                : null);

  void _submit() => submit([_problem], _isCodeSent ? _change : _sendCode);

  @override
  Widget build(BuildContext context) {
    final issue = shown([_problem]).single;
    return _isCodeSent
        ? AccountPage(
            title: 'Check your email',
            note: 'Enter the $codeLength-digit code we sent to $_typedEmail.',
            isSending: isSending,
            children: [
              CodeField(
                controller: _code,
                onChanged: (code) {
                  edited();
                  // Nothing is left to do after the last digit.
                  if (code.length == codeLength) _submit();
                },
                problem: issue,
              ),
              CodeNote(isNewSent: _isNewCodeSent, onNew: _sendCode),
              SubmitButton(
                label: 'Change email',
                onTap: _submit,
                isSending: isSending,
                error: error,
                onToken: onToken,
              ),
            ],
          )
        : AccountPage(
            title: 'Change email',
            note:
                'Now it is ${widget.account.email}. It changes once you enter the code we send to the new one.',
            isSending: isSending,
            children: [
              EmailField(
                controller: _email,
                onChanged: (_) => edited(),
                problem: issue,
                label: 'New email',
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
}
