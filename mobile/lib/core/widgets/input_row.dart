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
    this.onChanged,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final bool numeric;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => FieldRow(
    label: label,
    icon: icon,
    trailing: SizedBox(
      width: 120,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.end,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
            : null,
        decoration: InputDecoration(hintText: hint),
        onChanged: onChanged,
      ),
    ),
  );
}
