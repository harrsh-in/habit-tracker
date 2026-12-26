import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/features/download/cloud_painter.dart';
import 'package:nudge/features/download/dash_painter.dart';

// Data running from the cloud into the phone. It runs on its own (user choice) while [isMoving], and stands still when the phone asks for reduced motion. It shows no items, as nobody knows yet what the account has (user choice).
class DownloadAnimation extends StatefulWidget {
  const DownloadAnimation({required this.isMoving, super.key});

  final bool isMoving;

  @override
  State<DownloadAnimation> createState() => _DownloadAnimationState();
}

class _DownloadAnimationState extends State<DownloadAnimation>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: dashDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(DownloadAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isMoving != widget.isMoving) _run();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _run() {
    if (widget.isMoving && !MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Only a picture: the text under it says what happens.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Column(
          spacing: space8,
          children: [
            CustomPaint(
              size: const Size(downloadCloudWidth, downloadCloudHeight),
              painter: CloudPainter(colors.muted),
            ),
            CustomPaint(
              size: const Size.square(downloadFlowSize),
              painter: DashPainter(_controller, colors.highlight),
            ),
            // Thin lines and a speaker slot: the phone icons of Material look heavy at this size (user choice).
            Container(
              width: downloadPhoneWidth,
              height: downloadPhoneHeight,
              padding: const EdgeInsets.all(space8),
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                border: Border.all(color: colors.muted, width: space2),
                borderRadius: corners,
              ),
              child: Container(
                width: space16,
                height: space2,
                color: colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
