import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/category_icon.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/features/habit/calendar_tab.dart';
import 'package:habit_tracker/features/habit/habit_provider.dart';
import 'package:habit_tracker/features/habit/stats_tab.dart';
import 'package:material_ui/material_ui.dart';

// One habit or recurring task in three tabs: Calendar, Statistics and Edit. All tabs stay built, so an unsaved edit survives a visit to another tab.
class HabitScreen extends ConsumerWidget {
  const HabitScreen({
    required this.actionId,
    required this.tab,
    required this.editor,
    super.key,
  });

  final String actionId;
  final HabitTab tab;

  // Builds the Edit tab. The router passes the form in, so this feature does not depend on another feature.
  final Widget Function(ActionItem item) editor;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final item = widgetRef.watch(habitProvider(actionId)).value;
    if (item == null) return const Scaffold();
    return DefaultTabController(
      length: HabitTab.values.length,
      initialIndex: tab.index,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(item.title),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: sidePadding),
                  child: CategoryIcon(item.category),
                ),
              ],
              bottom: TabBar(
                tabs: [
                  for (final habitTab in HabitTab.values)
                    Tab(text: habitTab.label),
                ],
              ),
            ),
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => FadeOnChange(
                value: controller.index,
                child: IndexedStack(
                  index: controller.index,
                  children: [CalendarTab(item), StatsTab(item), editor(item)],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
