import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/widgets/amount_panel.dart';
import 'package:nudge/core/widgets/entry_sheet_header.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/reset_row.dart';
import 'package:nudge/core/widgets/skip_row.dart';
import 'package:nudge/core/widgets/status_cells.dart';

// Asks for the status of the item on [day], today or earlier, and saves it. Closing the sheet with no choice changes nothing. A single task is only Pending or Done, and a numeric item has only its number, Skip and Reset (user choice).
Future<void> changeStatus(
  BuildContext context,
  WidgetRef widgetRef,
  HabitLog log,
  DateTime day,
) async {
  final actionId = log.item.actionId;
  final database = widgetRef.read(databaseProvider);
  final messenger = ScaffoldMessenger.of(context);
  final status = await showModalBottomSheet<ItemStatus>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _StatusSheet(
      log: log,
      day: day,
      onReset: () => unawaited(
        saveOrTell(messenger, () => resetEntry(database, actionId, day)),
      ),
    ),
  );
  if (status == null) return;
  await saveOrTell(
    messenger,
    () => saveEntry(database, actionId, day, status: status),
  );
}

// Closes with the chosen status, or with nothing after a number or a reset, which are saved on their own.
class _StatusSheet extends StatelessWidget {
  const _StatusSheet({
    required this.log,
    required this.day,
    required this.onReset,
  });

  final HabitLog log;
  final DateTime day;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final item = log.item;
    final isOneOff = item.kind == ActionKind.oneOff;
    final entry = log.entryOn(day);
    final result = log.results[isoDate(day)];
    final target = entry?.target ?? item.target;
    return SafeArea(
      // Scrolls only when large text makes it taller than the screen.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EntrySheetHeader(item: item, day: day),
            const Hairline(),
            if (target == null)
              StatusCells(
                statuses: [
                  ItemStatus.pending,
                  if (!isOneOff) ItemStatus.skipped,
                  ItemStatus.done,
                  if (!isOneOff) ItemStatus.failed,
                ],
                selected: result ?? ItemStatus.pending,
                future: false,
                onSelect: (status) => Navigator.pop(context, status),
              )
            else ...[
              AmountPanel(
                item: item,
                day: day,
                entry: entry,
                target: target,
                onEdited: () => Navigator.pop(context),
              ),
              const Hairline(),
              SkipRow(
                selected: result == ItemStatus.skipped,
                onTap: () => Navigator.pop(context, ItemStatus.skipped),
              ),
              ResetRow(
                onTap: () {
                  Navigator.pop(context);
                  onReset();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
