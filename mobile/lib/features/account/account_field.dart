import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/field_hint.dart';

// A tall text field with a label that moves up inside it, so a filled field still says what it is.
class AccountField extends StatefulWidget {
  const AccountField({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.keyboardType,
    this.problem,
    this.hint,
    this.hintHeight = 0,
    this.onSubmitted,
    this.autofillHints,
    this.capitalization = TextCapitalization.none,
    this.maxLength,
    this.obscured = false,
    this.trailing,
    super.key,
  });

  const AccountField.name({
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    required String? problem,
    VoidCallback? onSubmitted,
    Key? key,
  }) : this(
         key: key,
         label: 'Name',
         controller: controller,
         onChanged: onChanged,
         keyboardType: TextInputType.name,
         problem: problem,
         onSubmitted: onSubmitted,
         autofillHints: const [AutofillHints.name],
         capitalization: TextCapitalization.words,
         maxLength: nameMaxLength,
       );

  const AccountField.email({
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    required String? problem,
    String label = 'Email',
    VoidCallback? onSubmitted,
    Key? key,
  }) : this(
         key: key,
         label: label,
         controller: controller,
         onChanged: onChanged,
         keyboardType: TextInputType.emailAddress,
         problem: problem,
         onSubmitted: onSubmitted,
         autofillHints: const [AutofillHints.email],
       );

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  // Shown under the field, which gets a red outline.
  final String? problem;
  // Takes the place of the text of [problem].
  final Widget? hint;
  // Stays in view above the keyboard while the field has the focus.
  final double hintHeight;
  // Set on the last field: the keyboard then sends the form. Before that it goes to the next field.
  final VoidCallback? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextCapitalization capitalization;
  final int? maxLength;
  final bool obscured;
  final Widget? trailing;

  @override
  State<AccountField> createState() => _AccountFieldState();
}

class _AccountFieldState extends State<AccountField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onSubmitted = widget.onSubmitted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _focus,
          builder: (context, field) => AnimatedContainer(
            duration: fadeDuration,
            constraints: const BoxConstraints(minHeight: accountFieldHeight),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: corners,
            ),
            // In front, as a border behind would move the text when it gets wider.
            foregroundDecoration: BoxDecoration(
              borderRadius: corners,
              border: Border.all(
                color: widget.problem != null
                    ? colors.failed
                    : _focus.hasFocus
                    ? colors.highlight
                    : colors.border,
                width: _focus.hasFocus ? activeOutlineWidth : outlineWidth,
              ),
            ),
            child: field,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  scrollPadding: EdgeInsets.fromLTRB(
                    space20,
                    space20,
                    space20,
                    space20 + widget.hintHeight,
                  ),
                  focusNode: _focus,
                  onChanged: widget.onChanged,
                  keyboardType: widget.keyboardType,
                  textInputAction: onSubmitted == null
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onSubmitted: onSubmitted == null
                      ? null
                      : (_) => onSubmitted(),
                  autofillHints: widget.autofillHints,
                  textCapitalization: widget.capitalization,
                  maxLength: widget.maxLength,
                  obscureText: widget.obscured,
                  // The keyboard must not learn or change what is typed here. Suggestions stay on for an email, as Flutter gives Android the keyboard of a password without them.
                  autocorrect: false,
                  enableSuggestions:
                      widget.keyboardType == TextInputType.emailAddress,
                  style: rowStyle,
                  decoration: InputDecoration(
                    isCollapsed: false,
                    labelText: widget.label,
                    labelStyle: rowStyle.copyWith(color: colors.muted),
                    floatingLabelStyle: rowStyle.copyWith(color: colors.muted),
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: sidePadding,
                      vertical: space8,
                    ),
                  ),
                ),
              ),
              ?widget.trailing,
            ],
          ),
        ),
        widget.hint ??
            FieldHint(
              widget.problem,
              indent: sidePadding,
              color: colors.failed,
            ),
        const SizedBox(height: space12),
      ],
    );
  }
}
