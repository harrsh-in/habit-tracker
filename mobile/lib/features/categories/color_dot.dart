import 'package:habit_tracker/core/category_colors.dart';
import 'package:material_ui/material_ui.dart';

// A round sample of a category color, with a check when it is [selected].
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {this.size, this.selected = false, super.key});

  final Color color;
  // Null fills the space it is given.
  final double? size;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: selected ? Icon(Icons.check, color: onCategoryColor(color)) : null,
  );
}
