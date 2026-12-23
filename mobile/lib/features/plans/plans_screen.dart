import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/tab_pages.dart';
import 'package:habit_tracker/features/plans/items_view.dart';
import 'package:habit_tracker/features/plans/repeating_tab.dart';
import 'package:habit_tracker/features/plans/sort_tasks.dart';
import 'package:habit_tracker/features/plans/task_card.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (label: 'Habits', page: RepeatingTab(ActionKind.habit)),
  (label: 'Recurring tasks', page: RepeatingTab(ActionKind.recurring)),
  (
    label: 'Single tasks',
    page: ItemsView(
      kind: ActionKind.oneOff,
      sort: sortTasks,
      cardBuilder: TaskCard.new,
    ),
  ),
];

// Every item of the app, one tab for each kind.
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: DefaultTabController(
      length: _tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              sidePadding,
              space20,
              sidePadding,
              space8,
            ),
            child: Semantics(
              header: true,
              child: const Text('Plans', style: titleStyle),
            ),
          ),
          TabBar(
            labelPadding: const EdgeInsets.symmetric(horizontal: space4),
            tabs: [
              for (final tab in _tabs)
                // Shrinks a name that is too wide for its third of the screen, such as with large text.
                Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(tab.label),
                  ),
                ),
            ],
          ),
          Expanded(
            child: TabPages([
              for (final tab in _tabs) tab.page,
            ], canSwipe: true),
          ),
        ],
      ),
    ),
  );
}
