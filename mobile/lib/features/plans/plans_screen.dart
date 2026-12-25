import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/tab_pages.dart';
import 'package:nudge/features/plans/items_view.dart';
import 'package:nudge/features/plans/repeating_tab.dart';
import 'package:nudge/features/plans/sort_tasks.dart';
import 'package:nudge/features/plans/task_card.dart';

const _tabs = [
  (
    kind: ActionKind.habit,
    label: 'Habits',
    page: RepeatingTab(ActionKind.habit),
  ),
  (
    kind: ActionKind.recurring,
    label: 'Recurring tasks',
    page: RepeatingTab(ActionKind.recurring),
  ),
  (
    kind: ActionKind.oneOff,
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

  void _logTab(int index) =>
      logEvent(UsageEvent.plansTabOpened, {'kind': _tabs[index].kind.name});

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
            onTap: (index) {
              haptic();
              _logTab(index);
            },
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
            ], onSwipe: _logTab),
          ),
        ],
      ),
    ),
  );
}
