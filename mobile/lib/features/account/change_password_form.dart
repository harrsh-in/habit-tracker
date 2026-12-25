import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/password_field.dart';
import 'package:nudge/features/account/submit_button.dart';

// The server refuses a new password without the current one.
class ChangePasswordForm extends ConsumerStatefulWidget {
  const ChangePasswordForm(this.account, {super.key});

  final Account account;

  @override
  ConsumerState<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends ConsumerState<ChangePasswordForm>
    with AccountRequest<ChangePasswordForm> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmed = TextEditingController();
  late final _fields = [_current, _password, _confirmed];

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _change({bool acceptsLeak = false}) {
    final notifier = ref.read(accountProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    return send((api) async {
      await notifier.save(
        await api.changePassword(
          widget.account,
          current: _current.text,
          password: _password.text,
          acceptsLeak: acceptsLeak,
        ),
      );
      savePassword();
      logEvent(UsageEvent.passwordChanged);
      tell(messenger, 'Password changed. Other phones are logged out.');
      if (!mounted) return;
      for (final field in _fields) {
        field.clear();
      }
    }, onLeakAccepted: () => _change(acceptsLeak: true));
  }

  List<String?> get _problems => [
    passwordProblem(_current.text),
    passwordProblem(_password.text),
    _confirmed.text == _password.text
        ? null
        : 'The new passwords do not match.',
  ];

  void _submit() => submit(_problems, _change);

  @override
  Widget build(BuildContext context) {
    final [currentIssue, passwordIssue, confirmedIssue] = shown(_problems);
    return AbsorbPointer(
      absorbing: isSending,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: const Text('Change password', style: headingStyle),
          ),
          const SizedBox(height: space16),
          PasswordField(
            controller: _current,
            onChanged: (_) => edited(),
            problem: currentIssue,
            label: 'Current password',
          ),
          PasswordField(
            controller: _password,
            onChanged: (_) => edited(),
            problem: passwordIssue,
            label: 'New password',
            isNew: true,
            showsRules: true,
          ),
          PasswordField(
            controller: _confirmed,
            onChanged: (_) => edited(),
            problem: confirmedIssue,
            label: 'Confirm new password',
            isNew: true,
            onSubmitted: _submit,
          ),
          SubmitButton(
            label: 'Change password',
            onTap: _submit,
            isSending: isSending,
            error: error,
          ),
        ],
      ),
    );
  }
}
