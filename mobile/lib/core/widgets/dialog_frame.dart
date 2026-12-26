import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/bar_button.dart';
import 'package:nudge/core/widgets/divided_row.dart';
import 'package:nudge/core/widgets/hairline.dart';

const defaultCancelLabel = 'Cancel';

class DialogFrame extends StatelessWidget {
  const DialogFrame({
    required this.title,
    required this.child,
    this.actions = true,
    this.cancelLabel = defaultCancelLabel,
    this.confirmLabel = 'Confirm',
    this.confirmColor,
    this.onConfirm,
    this.footer,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final String title;
  final Widget child;
  final bool actions;
  final String cancelLabel;
  final String confirmLabel;
  // Defaults to the text color.
  final Color? confirmColor;
  final VoidCallback? onConfirm;
  // Takes the place of the two text actions.
  final Widget? footer;
  // Around [child].
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 32,
        vertical: space24,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: dialogTitleStyle.copyWith(color: colors.text),
            ),
          ),
          const Hairline(),
          Flexible(
            child: SingleChildScrollView(padding: padding, child: child),
          ),
          if (footer case final footer?) ...[
            const Hairline(),
            footer,
          ] else if (actions) ...[
            const Hairline(),
            DividedRow([
              BarButton(
                cancelLabel,
                color: colors.muted,
                onPressed: () => Navigator.pop(context),
              ),
              BarButton(
                confirmLabel,
                color: confirmColor ?? colors.text,
                onPressed: onConfirm,
              ),
            ]),
          ],
        ],
      ),
    );
  }
}
