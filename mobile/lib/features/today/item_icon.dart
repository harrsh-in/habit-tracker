import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/category_icon.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// The category icon on a square in a soft tint of its color.
class ItemIcon extends StatelessWidget {
  const ItemIcon(this.category, {super.key});

  final String category;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.soft(categoryStyle(colors, category).color),
        borderRadius: BorderRadius.circular(mediumRadius),
      ),
      child: SizedBox.square(
        dimension: rowTileSize,
        child: CategoryIcon(category, size: mediumIconSize),
      ),
    );
  }
}
