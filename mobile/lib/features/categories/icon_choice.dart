import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/category_icons.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/tappable.dart';

// One icon of the icon sheet, in the color of the category. The selected one looks like the category tile.
class IconChoice extends StatelessWidget {
  const IconChoice({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Tappable(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? color : colors.subtle,
            borderRadius: BorderRadius.circular(mediumRadius),
          ),
          child: Icon(
            categoryIcon(name),
            size: largeIconSize,
            color: selected ? onCategoryColor(color) : colors.readable(color),
          ),
        ),
      ),
    );
  }
}
