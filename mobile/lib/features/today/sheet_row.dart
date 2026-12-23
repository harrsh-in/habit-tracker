import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

// An action of the entry sheet: icon and label, with an optional small [caption] above the label. [color] replaces the text color (a chosen state).
class SheetRow extends StatelessWidget {
  const SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.caption,
    this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? caption;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = color ?? colors.text;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: rowHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: sidePadding,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: hairlineSide(colors)),
          ),
          child: Row(
            spacing: rowGap,
            children: [
              Icon(icon, size: rowIconSize, color: tint),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (caption case final captionText?)
                      Text(
                        captionText,
                        style: hintStyle.copyWith(color: colors.muted),
                      ),
                    FadeOnChange(
                      value: label,
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: rowStyle.copyWith(color: tint),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
