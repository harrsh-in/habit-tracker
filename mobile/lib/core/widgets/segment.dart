import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';

// Without an [icon] a segment is text only.
typedef SegmentedBarItem<T> = ({T value, String label, IconData? icon});

// One segment of a `SegmentedBar`. Its icon and label change color as the indicator slides under them.
class Segment extends StatelessWidget {
  const Segment({
    required this.item,
    required this.selected,
    required this.duration,
    required this.onTap,
    required this.isStacked,
    super.key,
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
