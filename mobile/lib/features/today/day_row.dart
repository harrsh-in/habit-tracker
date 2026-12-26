import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/row_metrics.dart';
import 'package:nudge/core/widgets/hairline.dart';

// One row of the day as [animation] grows it in or shrinks it away, under a hairline unless it is the first.
class DayRow extends StatelessWidget {
  const DayRow({
    required this.index,
    required this.animation,
    required this.curve,
    required this.child,
    super.key,
  });

  final int index;
  final Animation<double> animation;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = animation.drive(CurveTween(curve: curve));
    return SizeTransition(
      sizeFactor: progress,
      child: FadeTransition(
        opacity: progress,
        child: Column(
          children: [
            if (index > 0) const Hairline(indent: rowDividerInset),
            child,
          ],
        ),
      ),
    );
  }
}
