import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/features/today/add_sheet.dart';
import 'package:nudge/features/today/date_header.dart';
import 'package:nudge/features/today/date_strip.dart';
import 'package:nudge/features/today/day_list.dart';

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
      onPressed: withHaptic(() => showAddSheet(context)),
      child: const Icon(Icons.add),
    ),
  );
}
