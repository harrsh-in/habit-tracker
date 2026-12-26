import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/tappable.dart';

// Row height the date and year grids give each tile.
const dateTileRow = 48.0;

// A row of date tiles for each week, one column for each weekday.
const weekGrid = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: DateTime.daysPerWeek,
  mainAxisExtent: dateTileRow,
);

// Rounded, softly filled tile for one date or year. [selected] is the strong fill, [today] adds a thin outline. Text inside takes its color from the tile.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      child: Tappable(
        onTap: onTap,
        child: Padding(
          padding: margin,
          child: AnimatedContainer(
            duration: fadeDuration,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: corners,
              color: selected
                  ? colors.highlight
                  : fill ?? (filled ? colors.subtle : null),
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
