import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// Row height the date and year grids give each tile.
const dateTileRow = 48.0;

// Rounded, softly filled tile for one date or year. [selected] is the strong fill, [today] adds a thin outline. Text inside takes its color from the tile. A tap draws no ripple (app rule), so this is a GestureDetector.
class DateTile extends StatelessWidget {
  const DateTile({
    super.key,
    required this.child,
    required this.onTap,
    this.selected = false,
    this.today = false,
    this.filled = true,
    this.fill,
    this.outline,
    this.textColor,
    this.margin = const EdgeInsets.all(space4),
    this.radius = mediumRadius,
  });

  final Widget child;
  // Null makes the tile inert (a day that cannot be picked).
  final VoidCallback? onTap;
  final bool selected;
  final bool today;
  // False leaves the tile without a fill (days of another month).
  final bool filled;
  // Replace the soft fill and the outline, for a tile with its own color.
  final Color? fill;
  final Color? outline;
  final Color? textColor;
  final EdgeInsets margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: margin,
          child: AnimatedContainer(
            duration: fadeDuration,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: selected
                  ? colors.highlight
                  : fill ?? (filled ? colors.cell : null),
              border: switch (outline) {
                final color? => Border.all(color: color),
                _ when today && !selected => Border.all(
                  color: colors.highlight,
                ),
                _ => null,
              },
            ),
            child: AnimatedDefaultTextStyle(
              duration: fadeDuration,
              style: DefaultTextStyle.of(context).style.copyWith(
                color: selected ? colors.onHighlight : textColor ?? colors.text,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
