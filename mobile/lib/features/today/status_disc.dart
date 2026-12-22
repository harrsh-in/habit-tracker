import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// Grey clock while waiting (faint with no fill on a future date), green check
// when done, red cross when failed. It does nothing on tap: marking done is a
// later step.
class StatusDisc extends StatelessWidget {
  const StatusDisc(this.status, {super.key});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, color, fill) = switch (status) {
      ItemStatus.pending => (Icons.schedule, c.muted, c.cell),
      ItemStatus.upcoming => (Icons.schedule, c.faint, null),
      ItemStatus.done => (Icons.check, c.done, c.doneSoft),
      ItemStatus.failed => (Icons.close, c.failed, c.failedSoft),
      ItemStatus.skipped => (Icons.remove, c.skipped, c.skippedSoft),
    };
    return Semantics(
      label: status.label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
          child: SizedBox.square(
            dimension: rowTileSize,
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}
