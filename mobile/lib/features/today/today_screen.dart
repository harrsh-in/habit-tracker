import 'package:habit_tracker/features/today/add_sheet.dart';
import 'package:habit_tracker/features/today/date_header.dart';
import 'package:habit_tracker/features/today/date_strip.dart';
import 'package:habit_tracker/features/today/day_list.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: const SafeArea(
      child: Column(
        children: [
          DateHeader(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: DateStrip()),
                DayList(),
              ],
            ),
          ),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'New item',
      onPressed: () => showAddSheet(context),
      child: const Icon(Icons.add),
    ),
  );
}
