import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';

// Stacked answers of a dialog, in place of its two actions side by side.
class DialogButtons extends StatelessWidget {
  const DialogButtons(this.buttons, {super.key});

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(sidePadding),
    child: Column(spacing: space4, children: buttons),
  );
}
