import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

class Dropdown<T> extends StatelessWidget {
  const Dropdown({
    required this.title,
    required this.value,
    required this.values,
    required this.label,
    required this.onChanged,
    this.icon,
    super.key,
  });

  final String title;
  final IconData? icon;
  final T value;
  final List<T> values;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  Future<void> _open(BuildContext context) async {
    final v = await showDialog<T>(
      context: context,
      builder: (dialog) => DialogFrame(
        title: title,
        actions: false,
        child: Column(
          children: [
            for (final o in values)
              _Option(
                label: label(o),
                selected: o == value,
                onTap: () => Navigator.pop(dialog, o),
              ),
          ],
        ),
      ),
    );
    if (v != null) onChanged(v);
  }

  @override
  Widget build(BuildContext context) => FieldRow(
    label: title,
    icon: icon,
    value: label(value),
    onTap: () => _open(context),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Row(
            spacing: 16,
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.highlight : colors.muted,
                    width: 1.2,
                  ),
                ),
                child: selected
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.highlight,
                        ),
                        child: const SizedBox.square(dimension: 10),
                      )
                    : null,
              ),
              Text(label, style: rowStyle),
            ],
          ),
        ),
      ),
    );
  }
}
