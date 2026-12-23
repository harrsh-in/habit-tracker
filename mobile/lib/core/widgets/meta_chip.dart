import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// Small tag under an item title: kind with priority, reminder time. [color] replaces the grey of the text and tints the fill.
class MetaChip extends StatelessWidget {
  const MetaChip(this.label, {super.key, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = color ?? colors.muted;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color == null ? colors.cell : colors.soft(tint),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: space6,
          vertical: space2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: space4,
          children: [
            if (icon != null) Icon(icon, size: 12, color: tint),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: captionStyle.copyWith(color: tint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
