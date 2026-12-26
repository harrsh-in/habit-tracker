import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';

// The round button that adds something.
class AddButton extends StatelessWidget {
  const AddButton({required this.tooltip, required this.onPressed, super.key});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    // The add buttons of all tabs are in the tree at once, and two cannot share the default hero tag.
    heroTag: null,
    tooltip: tooltip,
    onPressed: withHaptic(onPressed),
    child: const Icon(Icons.add),
  );
}
