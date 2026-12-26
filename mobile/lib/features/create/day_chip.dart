import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/tappable.dart';

// A chip of the picked days: one day, or the "+" that adds one.
class DayChip extends StatelessWidget {
  const DayChip({
    required this.color,
    required this.onTap,
    required this.semantics,
    required this.child,
    super.key,
  });

  final Color color;
  final VoidCallback onTap;
  final String semantics;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantics,
    child: Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: space12, vertical: 7),
        decoration: BoxDecoration(color: color, borderRadius: corners),
        child: child,
      ),
    ),
  );
}
