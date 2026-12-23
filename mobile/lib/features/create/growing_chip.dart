import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// Grows a chip sideways from [begin] (0 is hidden, 1 is full), and shrinks it away when it is no longer [visible]. Then [onHidden] is called.
class GrowingChip extends StatelessWidget {
  const GrowingChip({
    required this.visible,
    required this.begin,
    required this.onHidden,
    required this.child,
    super.key,
  });

  final bool visible;
  final double begin;
  final VoidCallback onHidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: begin, end: visible ? 1 : 0),
    duration: slideDuration,
    curve: motionCurve,
    onEnd: visible ? null : onHidden,
    builder: (_, size, chip) => ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: size,
        heightFactor: 1,
        child: Opacity(opacity: size, child: chip),
      ),
    ),
    child: child,
  );
}
