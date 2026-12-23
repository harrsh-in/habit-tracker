import 'package:flutter/services.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

class InputRow extends StatelessWidget {
  const InputRow({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    this.numeric = false,
    this.integer = false,
    this.autofocus = false,
    this.onChanged,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final bool numeric;
  final bool integer;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => FieldRow(
    label: label,
    icon: icon,
    trailing: SizedBox(
      width: 120,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        textAlign: TextAlign.end,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: !integer)
            : null,
        inputFormatters: numeric
            ? [
                FilteringTextInputFormatter.allow(
                  // One point and 2 decimals, as numbers are shown with no more. 9 digits keep a total readable.
                  RegExp(integer ? r'[0-9]' : r'^\d{0,9}\.?\d{0,2}'),
                ),
              ]
            : null,
        decoration: InputDecoration(hintText: hint),
        onChanged: onChanged,
      ),
    ),
  );
}
