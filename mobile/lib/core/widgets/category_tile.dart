import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/category_icons.dart';
import 'package:nudge/core/row_metrics.dart';

// How a category looks wherever it is drawn: an icon on a solid square of its color, white on a dark color and dark on a light one (user choice).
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
