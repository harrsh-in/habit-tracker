import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';

// A text button that fills its cell of a bar: the actions of a dialog and the footer of a sheet.
class BarButton extends StatelessWidget {
  const BarButton(
    this.label, {
    required this.color,
    required this.onPressed,
    this.textStyle,
    super.key,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: color,
      minimumSize: const Size.fromHeight(rowHeight),
      shape: const RoundedRectangleBorder(),
      textStyle: textStyle,
    ),
    onPressed: withHaptic(onPressed),
    child: Text(label),
  );
}
