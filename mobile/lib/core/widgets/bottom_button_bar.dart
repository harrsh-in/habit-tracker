import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/main_button.dart';

// The main button at the foot of a screen or sheet, under the reason the last try failed. A null [onPressed] disables it.
class BottomButtonBar extends StatelessWidget {
  const BottomButtonBar(
    this.label, {
    required this.onPressed,
    this.error,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? error;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldHint(error, indent: sidePadding),
        Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: MainButton(label, onPressed: onPressed),
        ),
      ],
    ),
  );
}
