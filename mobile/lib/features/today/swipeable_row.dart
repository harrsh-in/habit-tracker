import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/delete_action.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/features/today/swipe_background.dart';
import 'package:material_ui/material_ui.dart';

// Left to right deletes (after a confirmation), right to left opens the edit screen. The row springs back at once, before the dialog or screen shows; it leaves the list only when the database updates.
class SwipeableRow extends ConsumerWidget {
  const SwipeableRow({required this.item, required this.child, super.key});

  final ActionItem item;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    return Dismissible(
      key: ValueKey(item.actionId),
      background: SwipeBackground(
        icon: Icons.delete_outline,
        label: 'Delete',
        color: colors.failed,
        fill: colors.failedSoft,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: SwipeBackground(
        icon: Icons.edit_outlined,
        label: 'Edit',
        color: colors.edit,
        fill: colors.editSoft,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        unawaited(
          direction == DismissDirection.startToEnd
              ? confirmDeleteAction(
                  context,
                  widgetRef.read(databaseProvider),
                  item,
                )
              : item.kind == ActionKind.habit
              ? context.push<void>(HabitTab.edit.path(item.actionId))
              : context.push<void>('/edit', extra: item),
        );
        return false;
      },
      child: ColoredBox(color: colors.background, child: child),
    );
  }
}
