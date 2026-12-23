import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/lists/item_logs_provider.dart';
import 'package:material_ui/material_ui.dart';

// The items of one [kind], a card for each, under an optional [header] that scrolls away with them. The add button goes straight to a new item, as the tab already says the kind.
class ItemsView extends ConsumerWidget {
  const ItemsView({
    required this.kind,
    required this.cardBuilder,
    this.header,
    this.sort,
    super.key,
  });

  final ActionKind kind;
  final Widget Function(HabitLog log) cardBuilder;
  final Widget? header;
  // Replaces the Home order.
  final List<HabitLog> Function(List<HabitLog> logs)? sort;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final name = kind.label.toLowerCase();
    void add() => context.push('/new?kind=${kind.name}');
    final logsAsync = widgetRef.watch(itemLogsProvider(kind));
    final loaded = logsAsync.value;
    final logs = loaded == null ? null : sort?.call(loaded) ?? loaded;
    return Scaffold(
      body: logsAsync.hasError
          ? const LoadError()
          : logs == null
          ? null
          : logs.isEmpty
          ? EmptyState('No ${name}s yet.', onAdd: add)
          : ListView.separated(
              // Room at the end, so the add button never covers the last card.
              padding: const EdgeInsets.fromLTRB(
                space16,
                space8,
                space16,
                tapTargetSize + 2 * space16,
              ),
              itemCount: logs.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? space4 : space12),
              itemBuilder: (_, index) => index == 0
                  ? header ?? const SizedBox.shrink()
                  : KeyedSubtree(
                      key: ValueKey(logs[index - 1].item.actionId),
                      child: cardBuilder(logs[index - 1]),
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        // The add buttons of Today and the other tabs are still in the tree, and two buttons cannot share the default hero tag.
        heroTag: null,
        tooltip: 'New $name',
        onPressed: add,
        child: const Icon(Icons.add),
      ),
    );
  }
}
