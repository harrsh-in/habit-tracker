import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/field_hint.dart';

const _routeName = 'amount';

// Returns the typed number (a null amount for an empty field), or null when cancelled. [hint] is the line under the field. A tap on the home screen widget can come while one is open: the new one takes its place.
Future<({double? amount})?> showAmountDialog(
  BuildContext context, {
  required String hint,
  double? initial,
}) {
  Navigator.of(
    context,
    rootNavigator: true,
  ).popUntil((route) => route.settings.name != _routeName);
  return showDialog<({double? amount})>(
    context: context,
    routeSettings: const RouteSettings(name: _routeName),
    builder: (_) => _AmountDialog(hint: hint, initial: initial),
  );
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.hint, required this.initial});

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

  // Never below 0. The cursor goes to the end, as setting the text alone would lose it.
  void _step(double amount) => setState(() {
    final text = formatNumber(max(0, amount));
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typed = double.tryParse(_controller.text);
    final amount = typed ?? 0;
    final isValid = typed != null || _controller.text.isEmpty;
    return DialogFrame(
      title: 'Enter number',
      confirmLabel: 'Save',
      onConfirm: isValid ? () => Navigator.pop(context, (amount: typed)) : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(space8, space12, space8, 0),
            child: Row(
              spacing: space8,
              children: [
                IconButton(
                  tooltip: 'Subtract 1',
                  color: colors.highlight,
                  onPressed: withHaptic(
                    amount > 0 ? () => _step(amount - 1) : null,
                  ),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [decimalInput],
                    decoration: const InputDecoration(hintText: '0'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  tooltip: 'Add 1',
                  color: colors.highlight,
                  onPressed: withHaptic(() => _step(amount + 1)),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          // Centered, like the number above it.
          DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            child: FieldHint(
              isValid ? widget.hint : 'Enter a number, for example 2.5.',
              indent: sidePadding,
            ),
          ),
        ],
      ),
    );
  }
}
