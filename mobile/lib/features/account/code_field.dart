import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/field_hint.dart';

// The code from the email, one tile for each digit. The tiles only show it: one invisible text field over them takes the typing, so paste and autofill work.
class CodeField extends StatelessWidget {
  const CodeField({
    required this.controller,
    required this.onChanged,
    required this.problem,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final digits = controller.text;
    return Column(
      children: [
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                spacing: space8,
                children: [
                  for (var index = 0; index < codeLength; index++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: fadeDuration,
                        height: accountFieldHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: index < digits.length
                              ? colors.highlightSoft
                              : colors.surface,
                          borderRadius: BorderRadius.circular(mediumRadius),
                          border: Border.all(
                            color: problem != null
                                ? colors.failed
                                : index <= digits.length
                                ? colors.highlight
                                : colors.border,
                            // The digit that comes next.
                            width: index == digits.length ? 2 : 1,
                          ),
                        ),
                        child: index < digits.length
                            ? FittedBox(
                                child: Text(digits[index], style: titleStyle),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  decoration: const InputDecoration(
                    labelText: '$codeLength-digit code',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(codeLength),
                  ],
                ),
              ),
            ),
          ],
        ),
        FieldHint(problem, indent: space4, color: colors.failed),
      ],
    );
  }
}
