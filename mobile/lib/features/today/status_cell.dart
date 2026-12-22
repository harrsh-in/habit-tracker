import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// One choice of the entry sheet: a disc over a label. Chosen, it takes the color of its status. A null [onTap] means it cannot be chosen.
class StatusCell extends StatelessWidget {
  const StatusCell({
    required this.status,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final ItemStatus status;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = statusStyle(colors, status);
    final quiet = onTap == null ? colors.faint : colors.muted;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: space16),
            child: Column(
              spacing: space8,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? style.fill : colors.cell,
                  ),
                  child: SizedBox.square(
                    dimension: rowTileSize,
                    child: Icon(
                      style.icon,
                      size: mediumIconSize,
                      color: selected ? style.color : quiet,
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(mediumRadius),
                    color: selected ? style.fill : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    child: Text(
                      label,
                      style: labelStyle.copyWith(
                        color: selected ? style.color : quiet,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
