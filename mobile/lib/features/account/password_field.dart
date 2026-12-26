import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';
import 'package:nudge/features/account/account_field.dart';
import 'package:nudge/features/account/password_checks.dart';

// About the height of the bar and the rules at the normal text size.
const _checksHeight = 240.0;

// A hidden text with a button that shows it.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.onChanged,
    required this.problem,
    this.label = 'Password',
    this.isNew = false,
    this.showsRules = false,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? problem;
  final String label;
  // Lets the password manager offer a new password in place of the saved one.
  final bool isNew;
  // Shows under the field what the password needs, in place of the text of [problem].
  final bool showsRules;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _isShown = false;

  @override
  Widget build(BuildContext context) => AccountField(
    label: widget.label,
    controller: widget.controller,
    onChanged: widget.onChanged,
    keyboardType: TextInputType.visiblePassword,
    problem: widget.problem,
    hint: widget.showsRules
        ? PasswordChecks(
            widget.controller.text,
            hasProblem: widget.problem != null,
          )
        : null,
    hintHeight: widget.showsRules ? _checksHeight : 0,
    onSubmitted: widget.onSubmitted,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    obscured: !_isShown,
    trailing: HapticIconButton(
      tooltip: _isShown ? 'Hide password' : 'Show password',
      size: rowIconSize,
      icon: _isShown
          ? Icons.visibility_off_outlined
          : Icons.visibility_outlined,
      onPressed: () => setState(() => _isShown = !_isShown),
    ),
  );
}
