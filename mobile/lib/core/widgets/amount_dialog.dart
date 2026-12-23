import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/core/widgets/input_row.dart';
import 'package:material_ui/material_ui.dart';

// Returns the typed number (a null amount for an empty field), or null when cancelled. [hint] is the line under the field.
Future<({double? amount})?> showAmountDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String unit,
  required String hint,
  double? initial,
}) => showDialog<({double? amount})>(
  context: context,
  builder: (_) => _AmountDialog(
    title: title,
    confirmLabel: confirmLabel,
    unit: unit,
    hint: hint,
    initial: initial,
  ),
);

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.confirmLabel,
    required this.unit,
    required this.hint,
    required this.initial,
  });

  final String title;
  final String confirmLabel;
  final String unit;
  final String hint;
  final double? initial;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _controller = TextEditingController(
    text: switch (widget.initial) {
      final amount? => formatNumber(amount),
      null => null,
    },
  );

  @override
  void initState() {
    super.initState();
    // All selected, so typing replaces the old number.
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_controller.text);
    final isValid = amount != null || _controller.text.isEmpty;
    return DialogFrame(
      title: widget.title,
      confirmLabel: widget.confirmLabel,
      onConfirm: isValid
          ? () => Navigator.pop(context, (amount: amount))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InputRow(
            label: widget.unit,
            icon: Icons.straighten,
            controller: _controller,
            hint: '0',
            numeric: true,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          FieldHint(isValid ? widget.hint : 'Enter a number, for example 2.5.'),
        ],
      ),
    );
  }
}
