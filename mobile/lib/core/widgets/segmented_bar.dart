import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class SegmentedBarItem<T> {
  const SegmentedBarItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  // Optional: a segment can be text only.
  final IconData? icon;
}

// Equal-width segments with one shared indicator that slides to the selected one. Material's SegmentedButton is not used: its selected fill brings in a theme colour.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(mediumRadius);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : slideDuration;
    final index = items.indexWhere((item) => item.value == selected);
    return Container(
      height: tapTargetSize,
      decoration: BoxDecoration(color: colors.surface, borderRadius: radius),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(-1 + 2 * index / (items.length - 1), 0),
            duration: duration,
            curve: motionCurve,
            child: FractionallySizedBox(
              widthFactor: 1 / items.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: radius,
                  border: Border.all(color: colors.highlight),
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
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: space6,
                          ),
                          // Scales the content down instead of cutting it at large font sizes; the segments share a narrow row.
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: TweenAnimationBuilder(
                                tween: ColorTween(
                                  end: item.value == selected
                                      ? colors.highlight
                                      : colors.muted,
                                ),
                                duration: duration,
                                curve: motionCurve,
                                builder: (_, tint, _) => Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: space6,
                                  children: [
                                    if (item.icon != null)
                                      Icon(
                                        item.icon,
                                        size: smallIconSize,
                                        color: tint,
                                      ),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      style: hintStyle.copyWith(
                                        letterSpacing: 0.2,
                                        color: tint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
