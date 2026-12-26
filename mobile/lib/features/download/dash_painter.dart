import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';

const _lanes = 3;

// Dashed lines that run down, [progress] of one step.
class DashPainter extends CustomPainter {
  DashPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = space4
      ..strokeCap = StrokeCap.round;
    canvas.clipRect(Offset.zero & size);
    for (var lane = 1; lane <= _lanes; lane++) {
      final x = size.width * lane / (_lanes + 1);
      // Every other line is half a step ahead.
      final shift = (progress.value + (lane.isEven ? 0.5 : 0)) % 1;
      for (var y = (shift - 1) * dashStep; y < size.height; y += dashStep) {
        canvas.drawLine(Offset(x, y), Offset(x, y + dashStep / 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashPainter oldDelegate) => oldDelegate.color != color;
}
