import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/tappable.dart';

// An action of a bottom sheet: icon and label, with an optional small [caption] above the label. [color] replaces the text color (a chosen state).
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
      child: Tappable(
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
