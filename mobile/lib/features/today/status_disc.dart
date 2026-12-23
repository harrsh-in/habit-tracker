import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/row_metrics.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:material_ui/material_ui.dart';

// Grey clock while waiting (faint with no fill on a future date), grey dots when a number is below its target, green check when done, red cross when failed, grey minus when skipped. It does nothing on tap: the row opens the entry sheet.
class StatusDisc extends StatelessWidget {
  const StatusDisc(this.status, {super.key});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = statusStyle(colors, status);
    final (:icon, :color, :fill) = switch (status) {
      ItemStatus.pending || ItemStatus.inProgress => (
        icon: style.icon,
        color: colors.muted,
        fill: colors.cell,
      ),
      _ => style,
    };
    return Semantics(
      label: status.label,
      child: ExcludeSemantics(
        // The slower time: the entry sheet still slides away over the row while the disc changes.
        child: AnimatedContainer(
          duration: slideDuration,
          width: rowTileSize,
          height: rowTileSize,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
          child: AnimatedSwitcher(
            duration: slideDuration,
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: mediumIconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
