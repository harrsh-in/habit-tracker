import 'package:habit_tracker/features/today/add_sheet.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: const Center(child: Text('Today')),
    floatingActionButton: FloatingActionButton(
      onPressed: () => showAddSheet(context),
      child: const Icon(Icons.add),
    ),
  );
}
