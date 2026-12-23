import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/text_styles.dart';

// Shown in place of an empty list: what is missing and a button to add it.
class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {required this.onAdd, super.key});

  final String message;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, style: rowStyle.copyWith(color: context.colors.muted)),
        TextButton(onPressed: withHaptic(onAdd), child: const Text('Add')),
      ],
    ),
  );
}
