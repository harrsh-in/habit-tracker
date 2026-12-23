import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// The icon of a category in its color.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {this.size = rowIconSize, super.key});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (:icon, :color) = categoryStyle(context.colors, category);
    return Icon(icon, size: size, color: color);
  }
}
