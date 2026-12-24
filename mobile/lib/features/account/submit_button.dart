import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/reveal.dart';
import 'package:nudge/features/account/request_error.dart';

// The main action of an account page, with why the last try failed above it. It turns while the server answers.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    required this.label,
    required this.onTap,
    required this.isSending,
    required this.error,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSending;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Reveal(
          child: switch (error) {
            final message? => RequestError(message),
            null => null,
          },
        ),
        const SizedBox(height: space4),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(accountFieldHeight),
            textStyle: dialogTitleStyle,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(mediumRadius),
            ),
            // Still the same button while it waits.
            disabledBackgroundColor: colors.highlight,
          ),
          onPressed: isSending ? null : withHaptic(onTap),
          child: isSending
              ? SizedBox.square(
                  dimension: largeIconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onHighlight,
                    semanticsLabel: 'Sending',
                  ),
                )
              : Text(label),
        ),
        const SizedBox(height: space12),
      ],
    );
  }
}
