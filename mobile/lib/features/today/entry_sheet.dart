import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/open_item.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/amount_panel.dart';
import 'package:habit_tracker/core/widgets/entry_sheet_header.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/reminder_dialog.dart';
import 'package:habit_tracker/core/widgets/sheet_row.dart';
import 'package:habit_tracker/core/widgets/skip_row.dart';
import 'package:habit_tracker/core/widgets/status_cells.dart';
import 'package:habit_tracker/features/today/activity_sheet.dart';
import 'package:habit_tracker/features/today/day_entries.dart';
import 'package:habit_tracker/features/today/day_items.dart';
import 'package:habit_tracker/features/today/note_dialog.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/set_reminder.dart';
import 'package:habit_tracker/features/today/sheet_icon_bar.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showEntrySheet(
  BuildContext context,
  ActionItem item,
  DateTime day,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => EntrySheet(item: item, day: day),
);

// The result of an item on one day: choose Pending, Done or Fail, then the reminder, a note, Skip, Reset or the activity of the day. A one-off task is only Pending or Done, with no Skip or Reset (user choice). A numeric item has its number in place of the status (user choice). A choice of the status closes the sheet; a number keeps it open, to show how far the day is.
class EntrySheet extends ConsumerWidget {
  const EntrySheet({required this.item, required this.day, super.key});

  final ActionItem item;
  final DateTime day;

  Future<void> _save(
    BuildContext context,
    WidgetRef widgetRef,
    Future<void> Function(AppDatabase database) write,
  ) {
    final database = widgetRef.read(databaseProvider);
    return saveOrTell(ScaffoldMessenger.of(context), () => write(database));
  }

  // Closes the sheet at once and does not wait for the save, as a second tap during it would close the screen below too.
  Future<void> _saveAndClose(
    BuildContext context,
    WidgetRef widgetRef,
    Future<void> Function(AppDatabase database) write,
  ) {
    final saved = _save(context, widgetRef, write);
    Navigator.pop(context);
    return saved;
  }

  Future<void> _mark(
    BuildContext context,
    WidgetRef widgetRef,
    ItemStatus status,
  ) => _saveAndClose(
    context,
    widgetRef,
    (database) => saveEntry(database, item.actionId, day, status: status),
  );

  Future<void> _reset(BuildContext context, WidgetRef widgetRef) =>
      _saveAndClose(
        context,
        widgetRef,
        (database) => resetEntry(database, item.actionId, day),
      );

  Future<void> _editNote(
    BuildContext context,
    WidgetRef widgetRef,
    String? note,
  ) async {
    final text = await showNoteDialog(context, initial: note);
    if (text == null || !context.mounted) return;
    await _save(
      context,
      widgetRef,
      (database) => saveEntry(
        database,
        item.actionId,
        day,
        note: Value(text.isEmpty ? null : text),
      ),
    );
  }

  Future<void> _editReminder(
    BuildContext context,
    WidgetRef widgetRef,
    ReminderValue? current,
  ) async {
    final value = await showReminderDialog(context, initial: current);
    if (value == null || !context.mounted) return;
    await _save(
      context,
      widgetRef,
      (database) => setReminder(database, item.actionId, value),
    );
  }

  // Closes the sheet, then opens [live] full screen on [tab].
  void _open(BuildContext context, ActionItem live, HabitTab tab) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    unawaited(openItem(router, live, tab));
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final sheet = ModalRoute.of(context);
    // The sheet reads the selected date, so it closes when that date moves on (at midnight) and would no longer be [day]. A dialog or the activity sheet open over it closes first.
    widgetRef.listen(selectedDateProvider, (_, date) {
      if (date == day) return;
      Navigator.of(context)
        ..popUntil((route) => route == sheet)
        ..pop();
    });
    // The reminder can change while the sheet is open, so read the live item.
    final live =
        widgetRef
            .watch(dayItemsProvider)
            .value
            ?.where((dayItem) => dayItem.actionId == item.actionId)
            .firstOrNull ??
        item;
    final entry = widgetRef.watch(dayEntriesProvider).value?[item.actionId];
    final now = widgetRef.watch(todayProvider);
    final result = ItemStatus.resultOf(entry, now);
    final reminder = live.reminderValue;
    final isFuture = day.isAfter(now);
    final isOneOff = item.kind == ActionKind.oneOff;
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
                  ItemStatus.done,
                  if (!isOneOff) ItemStatus.failed,
                ],
                selected: result ?? ItemStatus.pending,
                future: isFuture,
                onSelect: (status) => _mark(context, widgetRef, status),
              )
            else
              AmountPanel(item: item, day: day, entry: entry, target: target),
            const Hairline(),
            SheetRow(
              icon: Icons.notifications_outlined,
              caption: 'Reminders',
              label: reminder == null
                  ? 'Not set'
                  : reminder.time.format(context),
              onTap: () => _editReminder(context, widgetRef, reminder),
            ),
            SheetRow(
              icon: Icons.chat_bubble_outline,
              label: entry?.note ?? 'Add note ...',
              onTap: () => _editNote(context, widgetRef, entry?.note),
            ),
            if (!isOneOff) ...[
              SkipRow(
                selected: result == ItemStatus.skipped,
                onTap: () => _mark(context, widgetRef, ItemStatus.skipped),
              ),
              SheetRow(
                icon: Icons.refresh,
                label: 'Reset entry',
                onTap: () => _reset(context, widgetRef),
              ),
            ],
            SheetRow(
              icon: Icons.history,
              label: 'Activity',
              onTap: () => showActivitySheet(context, live, day),
            ),
            FieldHint(
              isFuture
                  ? target == null
                        ? 'Days ahead cannot be marked done${isOneOff ? '' : ' or failed'} yet.'
                        : 'A number cannot be entered for days ahead yet.'
                  : null,
              indent: sidePadding,
            ),
            SheetIconBar(
              tabs: isOneOff ? const [HabitTab.edit] : HabitTab.values,
              onSelect: (tab) => _open(context, live, tab),
            ),
          ],
        ),
      ),
    );
  }
}
