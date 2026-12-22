import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

// Row height the date and year grids give each tile.
const dateTileRow = 48.0;

// Rounded, softly filled tile for one date or year. [selected] is the strong
// fill, [today] adds a thin outline. Text inside takes its color from the tile.
// A tap draws no ripple (app rule), so this is a GestureDetector.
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
    this.margin = const EdgeInsets.all(4),
    this.radius = 12,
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
    final c = context.colors;
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: margin,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: selected ? c.highlight : fill ?? (filled ? c.cell : null),
              border: outline != null
                  ? Border.all(color: outline!)
                  : today && !selected
                  ? Border.all(color: c.highlight)
                  : null,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: selected ? c.onHighlight : textColor ?? c.text,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
