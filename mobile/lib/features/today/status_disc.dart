import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// Grey clock while waiting (faint with no fill on a future date), green check when done, red cross when failed, grey minus when skipped. It does nothing on tap: the row opens the entry sheet.
class StatusDisc extends StatelessWidget {
  const StatusDisc(this.status, {super.key});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (:icon, :color, :fill) = status == ItemStatus.pending
        ? (icon: Icons.schedule, color: colors.muted, fill: colors.cell)
        : statusStyle(colors, status);
    return Semantics(
      label: status.label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
          child: SizedBox.square(
            dimension: rowTileSize,
            child: Icon(icon, size: mediumIconSize, color: color),
          ),
        ),
      ),
    );
  }
}
