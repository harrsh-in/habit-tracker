import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/features/account/account_problems.dart';

// A dialog that sends a request: its fields, and under them what went wrong or that it is sending.
class AccountDialog extends StatelessWidget {
  const AccountDialog({
    required this.title,
    required this.confirmLabel,
    required this.isSending,
    required this.error,
    required this.onSubmit,
    required this.child,
    this.confirmColor,
    super.key,
  });

  final String title;
  final String confirmLabel;
  final bool isSending;
  final String? error;
  final VoidCallback onSubmit;
  final Widget child;
  final Color? confirmColor;

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: title,
    confirmLabel: confirmLabel,
    confirmColor: confirmColor,
    onConfirm: isSending ? null : onSubmit,
    padding: const EdgeInsets.fromLTRB(
      sidePadding,
      sidePadding,
      sidePadding,
      0,
    ),
    child: Column(
      children: [
        child,
        FieldHint(isSending ? sendingLabel : error, indent: sidePadding),
      ],
    ),
  );
}
