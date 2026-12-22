import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// Shown in place of a list whose data could not be read, so a failed read is
// never mistaken for an empty or unchanged list.
class LoadError extends StatelessWidget {
  const LoadError({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Could not load your data.', style: rowStyle));
}
