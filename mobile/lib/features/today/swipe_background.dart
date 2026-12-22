import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// What a row shows behind it while it is swiped: a soft fill with an icon and a label in the action's colour, on the side the swipe starts from.
class SwipeBackground extends StatelessWidget {
  const SwipeBackground({
    required this.icon,
    required this.label,
    required this.color,
    required this.fill,
    required this.alignment,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color fill;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: fill,
    child: Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: space4,
          children: [
            Icon(icon, size: rowIconSize, color: color),
            Text(label, style: captionStyle.copyWith(color: color)),
          ],
        ),
      ),
    ),
  );
}
