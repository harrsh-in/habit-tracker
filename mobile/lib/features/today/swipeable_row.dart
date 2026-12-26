import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/delete_action.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/open_item.dart';
import 'package:nudge/features/today/swipe_background.dart';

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
        icon: deleteIcon,
        label: 'Delete',
        color: colors.failed,
        fill: colors.failedSoft,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: SwipeBackground(
        icon: editIcon,
        label: 'Edit',
        color: colors.text,
        fill: colors.highlightSoft,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        haptic();
        unawaited(
          direction == DismissDirection.startToEnd
              ? confirmDeleteAction(
                  context,
                  widgetRef.read(databaseProvider),
                  item,
                )
              : openItem(GoRouter.of(context), item, HabitTab.edit),
        );
        return false;
      },
      child: ColoredBox(color: colors.background, child: child),
    );
  }
}
