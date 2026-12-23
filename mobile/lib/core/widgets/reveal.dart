import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// Full-width content that grows and fades in when [child] is set, and shrinks and fades away when it is null.
class Reveal extends StatelessWidget {
  const Reveal({required this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final content = child;
    return IgnorePointer(
      // The old content stays until it has shrunk away, and must not take taps.
      ignoring: content == null,
      child: AnimatedSwitcher(
        duration: slideDuration,
        switchInCurve: motionCurve,
        switchOutCurve: motionCurve.flipped,
        transitionBuilder: (child, animation) => SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.topCenter,
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: content == null
            ? null
            // For content that changes its height while it is open.
            : AnimatedSize(
                duration: slideDuration,
                curve: motionCurve,
                alignment: Alignment.topCenter,
                child: SizedBox(width: double.infinity, child: content),
              ),
      ),
    );
  }
}
