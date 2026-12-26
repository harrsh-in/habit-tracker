import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';

// Without an [icon] a segment is text only.
typedef SegmentedBarItem<T> = ({T value, String label, IconData? icon});

// With the icon over the label.
const _stackedHeight = 72.0;

// Equal-width segments with one shared indicator that slides to the selected one. Material's SegmentedButton is not used: its selected fill does not slide.
class SegmentedBar<T> extends StatelessWidget {
  const SegmentedBar({
    required this.items,
    required this.selected,
    required this.onSelected,
    this.isStacked = false,
    super.key,
  });

  final List<SegmentedBarItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : slideDuration;
    final index = items.indexWhere((item) => item.value == selected);
    return Container(
      height: isStacked ? _stackedHeight : tapTargetSize,
      decoration: BoxDecoration(
        color: colors.highlightSoft,
        borderRadius: corners,
      ),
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
                  color: colors.highlight,
                  borderRadius: corners,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: _Segment(
                    item: item,
                    selected: item.value == selected,
                    duration: duration,
                    isStacked: isStacked,
                    onTap: () => onSelected(item.value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.item,
    required this.selected,
    required this.duration,
    required this.onTap,
    required this.isStacked,
  });

  final SegmentedBarItem<Object?> item;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tappable(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: space6),
            // Scales the content down instead of cutting it at large font sizes; the segments share a narrow row.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TweenAnimationBuilder(
                  tween: ColorTween(
                    end: selected ? colors.onHighlight : colors.muted,
                  ),
                  duration: duration,
                  curve: motionCurve,
                  builder: (_, tint, _) => Flex(
                    direction: isStacked ? Axis.vertical : Axis.horizontal,
                    mainAxisSize: MainAxisSize.min,
                    spacing: space6,
                    children: [
                      if (item.icon != null)
                        Icon(item.icon, size: smallIconSize, color: tint),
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
    );
  }
}
