import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/widgets/amount_panel.dart';
import 'package:habit_tracker/core/widgets/entry_sheet_header.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/sheet_row.dart';
import 'package:habit_tracker/core/widgets/skip_row.dart';
import 'package:habit_tracker/core/widgets/status_cells.dart';
import 'package:material_ui/material_ui.dart';

// Asks for the status of the item on [day], today or earlier, and saves it. Closing the sheet with no choice changes nothing. A single task is only Pending or Done, and a numeric item has only its number, Skip and Reset (user choice).
Future<void> changeStatus(
  BuildContext context,
  WidgetRef widgetRef,
  HabitLog log,
  DateTime day,
) async {
  final item = log.item;
  final isOneOff = item.kind == ActionKind.oneOff;
  final entry = log.entryOn(day);
  final result = log.results[isoDate(day)];
  final target = entry?.target ?? item.target;
  final database = widgetRef.read(databaseProvider);
  final messenger = ScaffoldMessenger.of(context);
  final status = await showModalBottomSheet<ItemStatus>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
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
              onSelect: (status) => Navigator.pop(sheetContext, status),
            )
          else ...[
            AmountPanel(
              item: item,
              day: day,
              entry: entry,
              target: target,
              onEdited: () => Navigator.pop(sheetContext),
            ),
            const Hairline(),
            SkipRow(
              selected: result == ItemStatus.skipped,
              onTap: () => Navigator.pop(sheetContext, ItemStatus.skipped),
            ),
            SheetRow(
              icon: Icons.refresh,
              label: 'Reset entry',
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(
                  saveOrTell(
                    messenger,
                    () => resetEntry(database, item.actionId, day),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    ),
  );
  if (status == null) return;
  await saveOrTell(
    messenger,
    () => saveEntry(database, item.actionId, day, status: status),
  );
}
