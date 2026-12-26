import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/bar_button.dart';
import 'package:nudge/core/widgets/divided_row.dart';
import 'package:nudge/core/widgets/hairline.dart';

// Full-width actions at the bottom of a bottom sheet, under a hairline: a quiet CLOSE, then the optional end action, which is the main one.
class SheetFooter extends StatelessWidget {
  const SheetFooter({super.key, this.endLabel, this.onEnd});

  final String? endLabel;
  // Null disables the end action.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Hairline(),
        DividedRow([
          BarButton(
            'CLOSE',
            color: colors.muted,
            textStyle: spacedLabelStyle,
            onPressed: () => Navigator.pop(context),
          ),
          if (endLabel case final label?)
            BarButton(
              label,
              color: colors.text,
              textStyle: spacedLabelStyle,
              onPressed: onEnd,
            ),
        ]),
      ],
    );
  }
}
