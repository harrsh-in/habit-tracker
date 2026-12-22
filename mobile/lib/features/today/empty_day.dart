import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/today/add_sheet.dart';
import 'package:material_ui/material_ui.dart';

class EmptyDay extends StatelessWidget {
  const EmptyDay({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Nothing on this day.',
          style: rowStyle.copyWith(color: context.colors.muted),
        ),
        TextButton(
          onPressed: () => showAddSheet(context),
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
