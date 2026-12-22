import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// Small tag under an item title: kind, priority, reminder time.
class MetaChip extends StatelessWidget {
  const MetaChip(this.label, {super.key, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.cell,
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
            if (icon != null) Icon(icon, size: 12, color: muted),
            Text(label, style: captionStyle.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
