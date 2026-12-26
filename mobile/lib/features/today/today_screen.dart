import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/add_button.dart';
import 'package:nudge/features/today/add_sheet.dart';
import 'package:nudge/features/today/date_header.dart';
import 'package:nudge/features/today/date_strip.dart';
import 'package:nudge/features/today/day_list.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({this.banner, super.key});

  // Over the dates. The router passes it in, so this feature does not depend on another feature.
  final Widget? banner;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const DateHeader(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: banner),
                const SliverToBoxAdapter(child: DateStrip()),
                const DayList(),
              ],
            ),
          ),
        ],
      ),
    ),
    floatingActionButton: AddButton(
      tooltip: 'New item',
      onPressed: () => showAddSheet(context),
    ),
  );
}
