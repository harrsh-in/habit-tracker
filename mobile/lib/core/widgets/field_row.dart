import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

const rowStyle = TextStyle(fontSize: 15);

class FieldRow extends StatelessWidget {
  const FieldRow({
    required this.label,
    this.icon,
    this.value,
    this.trailing,
    this.onTap,
    this.onClear,
    super.key,
  });

  final String label;
  final IconData? icon;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null
          ? null
          : () {
              FocusManager.instance.primaryFocus?.unfocus();
              onTap!();
            },
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.hairline, width: 0.5),
          ),
        ),
        child: Row(
          spacing: 16,
          children: [
            if (icon != null) Icon(icon, size: 22, color: colors.text),
            Text(label, style: rowStyle),
            if (trailing case final t?) ...[
              const Spacer(),
              t,
            ] else
              Expanded(
                child: Text(
                  value ?? 'Not set',
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: rowStyle.copyWith(
                    color: value == null ? colors.muted : colors.text,
                  ),
                ),
              ),
            if (value != null && onClear != null)
              Semantics(
                button: true,
                label: 'Clear',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClear,
                  child: Icon(Icons.close, size: 16, color: colors.text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
