import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/features/account/account_problems.dart';
import 'package:nudge/features/account/account_request.dart';
import 'package:nudge/features/account/name_field.dart';

Future<void> showChangeNameDialog(BuildContext context, Account account) =>
    showDialog<void>(
      context: context,
      builder: (_) => _ChangeNameDialog(account),
    );

class _ChangeNameDialog extends ConsumerStatefulWidget {
  const _ChangeNameDialog(this.account);

  final Account account;

  @override
  ConsumerState<_ChangeNameDialog> createState() => _ChangeNameDialogState();
}

class _ChangeNameDialogState extends ConsumerState<_ChangeNameDialog>
    with AccountRequest<_ChangeNameDialog> {
  late final _name = TextEditingController(text: widget.account.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final notifier = ref.read(accountProvider.notifier);
    final name = _name.text.trim();
    return send((api) async {
      await api.changeName(widget.account, name);
      await notifier.save(widget.account.copyWith(name: name));
      logEvent(UsageEvent.nameChanged);
      close();
    });
  }

  @override
  Widget build(BuildContext context) {
    final problem = nameProblem(_name.text.trim());
    void submitName() => submit([problem], _save);
    return DialogFrame(
      title: 'Change name',
      confirmLabel: 'Save',
      onConfirm: isSending ? null : submitName,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          sidePadding,
          sidePadding,
          sidePadding,
          0,
        ),
        child: Column(
          children: [
            NameField(
              controller: _name,
              onChanged: (_) => edited(),
              problem: shown([problem]).single,
              onSubmitted: submitName,
            ),
            FieldHint(isSending ? sendingLabel : error, indent: sidePadding),
          ],
        ),
      ),
    );
  }
}
