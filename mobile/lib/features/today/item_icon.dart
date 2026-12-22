import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// Neutral square with the outline icon of the item's category.
class ItemIcon extends StatelessWidget {
  const ItemIcon(this.category, {super.key});

  final String category;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.cell,
      borderRadius: BorderRadius.circular(mediumRadius),
    ),
    child: SizedBox.square(
      dimension: rowTileSize,
      child: Icon(
        categoryIcons[category],
        size: mediumIconSize,
        color: context.colors.text,
      ),
    ),
  );
}
