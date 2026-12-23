import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// The last row of the edit form: a red outline icon and label, like the rows above it.
class DeleteRow extends StatelessWidget {
  const DeleteRow({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.failed;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: rowHeight),
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Row(
          spacing: rowGap,
          children: [
            Icon(Icons.delete_outline, size: rowIconSize, color: color),
            Expanded(
              child: Text(label, style: rowStyle.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
