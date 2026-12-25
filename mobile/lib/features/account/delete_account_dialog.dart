import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/password_field.dart';

// Says what is erased, and asks for the password.
Future<void> showDeleteAccountDialog(BuildContext context, Account account) =>
    showDialog<void>(
      context: context,
      builder: (_) => _DeleteAccountDialog(account),
    );

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog(this.account);

  final Account account;

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog>
    with AccountRequest<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() {
    final notifier = ref.read(accountProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final database = ref.read(databaseProvider);
    return send((api) async {
      await api.deleteAccount(widget.account, password: _password.text);
      logEvent(UsageEvent.accountDeleted);
      // Before the account is gone from the phone, as the page below then closes itself.
      close();
      if (await saveOrTell(messenger, () async {
        await notifier.clear();
        await forgetOwner(database);
      })) {
        tell(messenger, 'Account erased from our server');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final problem = passwordProblem(_password.text);
    void submitPassword() => submit([problem], _delete);
    return DialogFrame(
      title: 'Delete account?',
      confirmLabel: 'Delete',
      confirmColor: context.colors.failed,
      onConfirm: isSending ? null : submitPassword,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          sidePadding,
          sidePadding,
          sidePadding,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space12,
          children: [
            const Text(
              'This erases your account from our server for good: your name, email, password, all logins, and the copy of your habits, tasks and notes. The account is removed, not hidden, and nobody can bring it back.',
              style: rowStyle,
            ),
            const Text(
              'Your habits and tasks stay on this phone.',
              style: rowStyle,
            ),
            PasswordField(
              controller: _password,
              onChanged: (_) => edited(),
              problem: shown([problem]).single,
              onSubmitted: submitPassword,
            ),
            FieldHint(isSending ? sendingLabel : error, indent: sidePadding),
          ],
        ),
      ),
    );
  }
}
