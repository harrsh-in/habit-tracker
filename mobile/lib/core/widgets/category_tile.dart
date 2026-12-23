import 'package:habit_tracker/core/category_colors.dart';
import 'package:habit_tracker/core/category_icons.dart';
import 'package:habit_tracker/core/row_metrics.dart';
import 'package:material_ui/material_ui.dart';

// How a category looks wherever it is drawn: a dark icon on a solid square of its color (user choice, from the user's screenshot).
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.icon,
    required this.color,
    this.size = rowTileSize,
    super.key,
  });

  // A name from `category_icons.dart`.
  final String icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Icon(
        categoryIcon(icon),
        size: size * 0.6,
        color: onCategoryColor(color),
      ),
    ),
  );
}
