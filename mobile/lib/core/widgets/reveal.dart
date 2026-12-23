import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// Full-width content that grows in when [child] is set and shrinks away when it is null.
class Reveal extends StatelessWidget {
  const Reveal({required this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: slideDuration,
    curve: motionCurve,
    alignment: Alignment.topCenter,
    child: SizedBox(width: double.infinity, child: child),
  );
}
