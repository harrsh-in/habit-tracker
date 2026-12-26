import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';

// The last row of the edit form: a red outline icon and label, like the rows above it.
class DeleteRow extends StatelessWidget {
  const DeleteRow({
    required this.label,
    required this.onTap,
    this.inset = sidePadding,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  // Space at both sides. 0 on a page that has its own padding.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.failed;
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: rowHeight),
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: Row(
          spacing: rowGap,
          children: [
            Icon(deleteIcon, size: rowIconSize, color: color),
            Expanded(
              child: Text(label, style: rowStyle.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
