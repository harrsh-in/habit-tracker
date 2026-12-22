import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

class SegmentedBarItem<T> {
  const SegmentedBarItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

// Equal-width segments with one shared indicator that slides to the selected
// one. Material's SegmentedButton is not used: its selected fill brings in a
// theme colour.
class SegmentedBar<T> extends StatelessWidget {
  const SegmentedBar({
    required this.items,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<SegmentedBarItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;

  Color _color(AppColors colors, SegmentedBarItem<T> item) =>
      item.value == selected ? colors.text : colors.muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(12);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    final index = items.indexWhere((i) => i.value == selected);
    return Container(
      height: 48,
      decoration: BoxDecoration(color: colors.surface, borderRadius: radius),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(-1 + 2 * index / (items.length - 1), 0),
            duration: duration,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / items.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: radius,
                  border: Border.all(color: colors.border),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: item.value == selected,
                    label: item.label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(item.value),
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 8,
                          children: [
                            Icon(
                              item.icon,
                              size: 18,
                              color: _color(colors, item),
                            ),
                            Text(
                              item.label,
                              style: rowStyle.copyWith(
                                color: _color(colors, item),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
