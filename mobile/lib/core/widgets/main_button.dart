import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';

// The main button of the app: filled and as wide as its space. A null [onPressed] disables it.
class MainButton extends StatelessWidget {
  const MainButton(
    this.label, {
    required this.onPressed,
    this.style,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  // For the few that differ, such as Stop of an alarm.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: style,
    onPressed: withHaptic(onPressed),
    child: Text(label),
  );
}
