import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:material_ui/material_ui.dart';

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
          child: FilledButton(onPressed: onSave, child: const Text('Save')),
        ),
      ],
    ),
  );
}
