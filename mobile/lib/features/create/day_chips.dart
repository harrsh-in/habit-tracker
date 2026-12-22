import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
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
      padding: const EdgeInsets.fromLTRB(60, 4, 24, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final d in days)
            _Chip(
              color: colors.highlightSoft,
              onTap: () => onRemove(d),
              semantics: 'Remove ${label(d)}',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Text(
                    label(d),
                    style: rowStyle.copyWith(color: colors.highlight),
                  ),
                  Icon(Icons.close, size: 14, color: colors.highlight),
                ],
              ),
            ),
          _Chip(
            color: colors.hairline,
            onTap: onAdd,
            semantics: 'Add',
            child: Icon(Icons.add, size: 18, color: colors.muted),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      ),
    ),
  );
}
