import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/item_icon.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/core/widgets/tab_pages.dart';
import 'package:nudge/features/habit/calendar_tab.dart';
import 'package:nudge/features/habit/habit_provider.dart';
import 'package:nudge/features/habit/stats_tab.dart';

// One habit or recurring task in three tabs: Calendar, Statistics and Edit. All tabs stay built, so an unsaved edit survives a visit to another tab.
class HabitScreen extends ConsumerWidget {
  const HabitScreen({
    required this.actionId,
    required this.tab,
    required this.editor,
    this.month,
    super.key,
  });

  final String actionId;
  final HabitTab tab;

  // The month the Calendar and Statistics tabs open on. Null is the current one.
  final DateTime? month;

  // Builds the Edit tab. The router passes the form in, so this feature does not depend on another feature.
  final Widget Function(ActionItem item) editor;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final itemAsync = widgetRef.watch(habitProvider(actionId));
    final item = itemAsync.value;
    if (item == null) {
      // The bar has the back button, so the screen is never a dead end.
      return Scaffold(
        appBar: AppBar(leading: const LeaveButton()),
        body: itemAsync.hasError ? const LoadError() : null,
      );
    }
    return DefaultTabController(
      length: HabitTab.values.length,
      initialIndex: tab.index,
      child: Scaffold(
        appBar: AppBar(
          leading: const LeaveButton(),
          title: Text(item.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: sidePadding),
              child: ItemIcon(item.categoryId, size: smallTileSize),
            ),
          ],
          bottom: TabBar(
            onTap: (index) {
              haptic();
              HabitTab.values[index].logOpened();
            },
            tabs: [
              for (final habitTab in HabitTab.values) Tab(text: habitTab.label),
            ],
          ),
        ),
        body: TabPages([
          CalendarTab(item, month: month),
          StatsTab(item, month: month),
          editor(item),
        ]),
      ),
    );
  }
}
