import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/tab_pages.dart';
import 'package:habit_tracker/features/lists/habits_tab.dart';
import 'package:material_ui/material_ui.dart';

const _comingSoon = Center(child: Text('Coming soon', style: rowStyle));

const _tabs = [
  (label: 'Habits', page: HabitsTab()),
  (label: 'Recurring tasks', page: _comingSoon),
  (label: 'Single tasks', page: _comingSoon),
];

// Every item of the app, one tab for each kind.
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: DefaultTabController(
      length: _tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              space20,
              space20,
              space20,
              space8,
            ),
            child: Semantics(
              header: true,
              child: const Text('Lists', style: titleStyle),
            ),
          ),
          TabBar(
            // Scrolls when large text makes the names too wide for the screen.
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: const EdgeInsets.symmetric(horizontal: space8),
            labelPadding: const EdgeInsets.symmetric(horizontal: space12),
            tabs: [for (final tab in _tabs) Tab(text: tab.label)],
          ),
          Expanded(child: TabPages([for (final tab in _tabs) tab.page])),
        ],
      ),
    ),
  );
}
