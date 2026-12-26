import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/row_metrics.dart';

// An icon on a filled circle, as large as a category tile. A new fill or icon fades in over [duration].
class IconDisc extends StatelessWidget {
  const IconDisc({
    required this.icon,
    required this.color,
    required this.fill,
    required this.duration,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color? fill;
  final Duration duration;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: duration,
    width: rowTileSize,
    height: rowTileSize,
    decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
    child: AnimatedSwitcher(
      duration: duration,
      child: Icon(
        icon,
        key: ValueKey(icon),
        size: mediumIconSize,
        color: color,
      ),
    ),
  );
}
