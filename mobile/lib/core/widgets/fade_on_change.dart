import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// Fades [child] in again each time [value] changes, so new content does not snap into place. The child keeps its state, and the old content is never drawn next to the new one. With [isSliver] the child is a sliver.
class FadeOnChange extends StatefulWidget {
  const FadeOnChange({
    required this.value,
    required this.child,
    this.isSliver = false,
    super.key,
  });

  final Object? value;
  final Widget child;
  final bool isSliver;

  @override
  State<FadeOnChange> createState() => _FadeOnChangeState();
}

class _FadeOnChangeState extends State<FadeOnChange>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: slideDuration,
    value: 1,
  );
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: motionCurve,
  );

  @override
  void didUpdateWidget(FadeOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.isSliver
      ? SliverFadeTransition(opacity: _opacity, sliver: widget.child)
      : FadeTransition(opacity: _opacity, child: widget.child);
}
