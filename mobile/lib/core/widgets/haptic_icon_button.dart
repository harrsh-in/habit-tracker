import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';

// An icon button with a light vibration. Its [tooltip] is also what a screen reader says.
class HapticIconButton extends StatelessWidget {
  const HapticIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double? size;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    iconSize: size,
    onPressed: withHaptic(onPressed),
    icon: Icon(icon),
  );
}
