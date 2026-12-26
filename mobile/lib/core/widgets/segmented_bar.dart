import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/segment.dart';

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
                  child: Segment(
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
