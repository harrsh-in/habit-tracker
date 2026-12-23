import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

class FieldRow extends StatelessWidget {
  const FieldRow({
    required this.label,
    this.icon,
    this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.onClear,
    this.inset = sidePadding,
    super.key,
  });

  final String label;
  final IconData? icon;
  final String? value;
  final Color? valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  // Space at both sides. 0 on a page that has its own padding.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canClear = value != null && onClear != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: switch (onTap) {
        final tap? => () {
          FocusManager.instance.primaryFocus?.unfocus();
          tap();
        },
        null => null,
      },
      child: Container(
        height: rowHeight,
        padding: EdgeInsets.only(left: inset, right: canClear ? 0 : inset),
        decoration: BoxDecoration(border: Border(bottom: hairlineSide(colors))),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: rowGap,
                children: [
                  if (icon != null)
                    Icon(icon, size: rowIconSize, color: colors.text),
                  if (trailing case final trailingWidget?) ...[
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: rowStyle,
                      ),
                    ),
                    trailingWidget,
                  ] else ...[
                    Text(label, style: rowStyle),
                    Expanded(
                      child: FadeOnChange(
                        value: value,
                        child: Text(
                          value ?? 'Not set',
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: rowStyle.copyWith(
                            color: value == null
                                ? colors.muted
                                : valueColor ?? colors.text,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (canClear)
              Semantics(
                button: true,
                label: 'Clear',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClear,
                  // The gap before the cross and the side padding after it take taps too.
                  child: Container(
                    width: tapTargetSize,
                    height: rowHeight,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: inset),
                    child: Icon(Icons.close, size: 16, color: colors.text),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
