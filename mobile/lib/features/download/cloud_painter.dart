import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';

// A cloud in one thin line, as the phone under it: the cloud icon of Material gets heavy when it is this large (user choice).
class CloudPainter extends CustomPainter {
  CloudPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    Path puff(double x, double y, double radius) => Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(width * x, height * y),
          radius: height * radius,
        ),
      );
    // Three puffs on a flat base, as one outline.
    final outline =
        [
          puff(0.52, 0.45, 0.45),
          puff(0.76, 0.65, 0.35),
          Path()..addRect(
            Rect.fromLTRB(width * 0.27, height * 0.65, width * 0.76, height),
          ),
        ].fold(
          puff(0.27, 0.65, 0.35),
          (whole, part) => Path.combine(PathOperation.union, whole, part),
        );
    canvas.drawPath(
      outline,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = space2,
    );
  }

  @override
  bool shouldRepaint(CloudPainter oldDelegate) => oldDelegate.color != color;
}
