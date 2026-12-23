import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/option_row.dart';
import 'package:material_ui/material_ui.dart';

class Dropdown<T> extends StatelessWidget {
  const Dropdown({
    required this.title,
    required this.value,
    required this.values,
    required this.label,
    required this.onChanged,
    this.icon,
    this.trailing,
    this.valueColor,
    this.inset = sidePadding,
    super.key,
  });

  final String title;
  final IconData? icon;
  final T value;
  final List<T> values;
  final String Function(T) label;
  // Shown at the end of each option in the dialog.
  final Widget Function(T)? trailing;
  final Color? valueColor;
  // Null shows the value in grey and opens nothing (a choice that is fixed).
  final ValueChanged<T>? onChanged;
  // See [FieldRow.inset].
  final double inset;

  Future<void> _open(BuildContext context) async {
    final picked = await showDialog<T>(
      context: context,
      builder: (dialog) => DialogFrame(
        title: title,
        actions: false,
        child: Column(
          children: [
            for (final option in values)
              OptionRow(
                label: label(option),
                selected: option == value,
                trailing: trailing?.call(option),
                onTap: () => Navigator.pop(dialog, option),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => FieldRow(
    label: title,
    icon: icon,
    value: label(value),
    valueColor: onChanged == null ? context.colors.muted : valueColor,
    inset: inset,
    onTap: onChanged == null ? null : () => _open(context),
  );
}
