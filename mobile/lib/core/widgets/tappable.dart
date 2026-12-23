import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';

// A tap area with no ripple (user rule) and a light vibration. Its empty parts take taps too.
class Tappable extends StatelessWidget {
  const Tappable({required this.onTap, required this.child, super.key});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: withHaptic(onTap),
    child: child,
  );
}
