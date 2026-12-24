import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/widgets/field_row.dart';

class InputRow extends StatelessWidget {
  const InputRow({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    this.numeric = false,
    this.integer = false,
    this.maxLength,
    this.onChanged,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final bool numeric;
  final bool integer;
  final int? maxLength;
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
            ? TextInputType.numberWithOptions(decimal: !integer)
            : null,
        inputFormatters: numeric
            ? (integer
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : decimalInput)
            : null,
        maxLength: maxLength,
        // No counter, as it does not fit in a row.
        decoration: InputDecoration(hintText: hint, counterText: ''),
        onChanged: onChanged,
      ),
    ),
  );
}
