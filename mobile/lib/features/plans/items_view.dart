import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_create.dart';
import 'package:nudge/core/widgets/add_button.dart';
import 'package:nudge/core/widgets/empty_state.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/plans/item_logs_provider.dart';
import 'package:nudge/features/plans/locked_card.dart';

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
    final name = kind.noun;
    void add() => openCreate(context, kind);
    final logsAsync = widgetRef.watch(itemLogsProvider(kind));
    final lockedAsync = widgetRef.watch(lockedItemsProvider(kind));
    final loaded = logsAsync.value;
    final logs = loaded == null ? null : sort?.call(loaded) ?? loaded;
    final locked = lockedAsync.value;
    return Scaffold(
      body: logsAsync.hasError || lockedAsync.hasError
          ? const LoadError()
          : logs == null || locked == null
          ? null
          : logs.isEmpty && locked.isEmpty
          ? EmptyState('No ${name}s yet.', onAdd: add)
          : ListView.separated(
              // Room at the end, so the add button never covers the last card.
              padding: const EdgeInsets.fromLTRB(
                space8,
                space8,
                space8,
                addButtonRoom,
              ),
              // The header, the open items, then the locked ones.
              itemCount: 1 + logs.length + locked.length,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? space4 : space12),
              itemBuilder: (_, index) {
                if (index == 0) return header ?? const SizedBox.shrink();
                if (index <= logs.length) {
                  return KeyedSubtree(
                    key: ValueKey(logs[index - 1].item.actionId),
                    child: cardBuilder(logs[index - 1]),
                  );
                }
                final item = locked[index - 1 - logs.length];
                return LockedCard(item, key: ValueKey(item.actionId));
              },
            ),
      floatingActionButton: AddButton(tooltip: 'New $name', onPressed: add),
    );
  }
}
