import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

// Full-width actions at the bottom of a bottom sheet, under a hairline. The start action is quiet ([AppColors.muted]), the optional end action is the main one.
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    super.key,
    required this.startLabel,
    required this.onStart,
    this.endLabel,
    this.onEnd,
  });

  final String startLabel;
  final VoidCallback onStart;
  final String? endLabel;
  // Null disables the end action.
  final VoidCallback? onEnd;

  Widget _button(String label, Color color, VoidCallback? onPressed) =>
      Expanded(
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: color,
            minimumSize: const Size.fromHeight(56),
            shape: const RoundedRectangleBorder(),
            textStyle: spacedLabelStyle,
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Hairline(),
        Row(
          children: [
            _button(startLabel, colors.muted, onStart),
            if (endLabel case final label?)
              _button(label, colors.highlight, onEnd),
          ],
        ),
      ],
    );
  }
}
