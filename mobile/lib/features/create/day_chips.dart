import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class DayChips extends StatelessWidget {
  const DayChips({
    required this.days,
    required this.label,
    required this.onRemove,
    required this.onAdd,
    super.key,
  });

  final List<int> days;
  final String Function(int) label;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        rowTextInset,
        space4,
        sidePadding,
        space8,
      ),
      child: Wrap(
        spacing: space8,
        runSpacing: space8,
        children: [
          for (final day in days)
            _Chip(
              color: colors.highlightSoft,
              onTap: () => onRemove(day),
              semantics: 'Remove ${label(day)}',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: space6,
                children: [
                  Text(
                    label(day),
                    style: rowStyle.copyWith(color: colors.text),
                  ),
                  Icon(
                    Icons.close,
                    size: tinyIconSize,
                    color: colors.highlight,
                  ),
                ],
              ),
            ),
          _Chip(
            color: colors.hairline,
            onTap: onAdd,
            semantics: 'Add',
            child: Icon(Icons.add, size: smallIconSize, color: colors.text),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.color,
    required this.onTap,
    required this.semantics,
    required this.child,
  });

  final Color color;
  final VoidCallback onTap;
  final String semantics;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantics,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: space12, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      ),
    ),
  );
}
