import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';

// A small filled circle.
class Dot extends StatelessWidget {
  const Dot(this.color, {this.size = dotSize, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: SizedBox.square(dimension: size),
  );
}
