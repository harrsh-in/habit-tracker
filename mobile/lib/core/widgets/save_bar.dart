import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/field_hint.dart';

// The Save button at the foot of the form, under the reason the last save failed. A null [onSave] disables it.
class SaveBar extends StatelessWidget {
  const SaveBar({required this.error, required this.onSave, super.key});

  final String? error;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldHint(error, indent: sidePadding),
        Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: FilledButton(
            onPressed: withHaptic(onSave),
            child: const Text('Save'),
          ),
        ),
      ],
    ),
  );
}
