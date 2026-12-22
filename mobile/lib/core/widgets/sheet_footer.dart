import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

// Two full-width actions at the bottom of a bottom sheet, under a hairline.
// The start action is quiet ([AppColors.muted]), the end action is the main one.
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    super.key,
    required this.startLabel,
    required this.onStart,
    required this.endLabel,
    required this.onEnd,
  });

  final String startLabel;
  final VoidCallback onStart;
  final String endLabel;
  // Null disables the end action.
  final VoidCallback? onEnd;

  Widget _button(String label, Color color, VoidCallback? onPressed) =>
      Expanded(
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: color,
            minimumSize: const Size.fromHeight(56),
            shape: const RoundedRectangleBorder(),
            textStyle: const TextStyle(fontSize: 14, letterSpacing: 0.8),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          _button(startLabel, c.muted, onStart),
          _button(endLabel, c.text, onEnd),
        ],
      ),
    );
  }
}
