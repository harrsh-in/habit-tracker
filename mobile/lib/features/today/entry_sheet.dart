import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/relative_time.dart';
import 'package:nudge/core/widgets/amount_panel.dart';
import 'package:nudge/core/widgets/entry_sheet_header.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/reset_row.dart';
import 'package:nudge/core/widgets/sheet_body.dart';
import 'package:nudge/core/widgets/sheet_row.dart';
import 'package:nudge/core/widgets/show_app_sheet.dart';
import 'package:nudge/core/widgets/skip_row.dart';
import 'package:nudge/core/widgets/status_cells.dart';
import 'package:nudge/features/today/activity_sheet.dart';
import 'package:nudge/features/today/day_entries.dart';
import 'package:nudge/features/today/day_items.dart';
import 'package:nudge/features/today/entry_sheet_actions.dart';
import 'package:nudge/features/today/future_hint.dart';
import 'package:nudge/features/today/note_dialog.dart';
import 'package:nudge/features/today/selected_date.dart';
import 'package:nudge/features/today/sheet_icon_bar.dart';

Future<void> showEntrySheet(
  BuildContext context,
  ActionItem item,
  DateTime day,
) {
  logEvent(UsageEvent.entrySheetOpened, {
    'kind': item.kind.name,
    'time': relativeTime(day, today()),
  });
  return showAppSheet<void>(context, (_) => EntrySheet(item: item, day: day));
}

// The result of an item on one day: choose Pending, Skip, Done or Fail, then the reminder, a note or the activity of the day. A one-off task is only Pending or Done (user choice). A numeric item has its number in place of the status, with Skip and Reset below (user choice). A choice of the status closes the sheet; a number keeps it open, to show how far the day is.
class EntrySheet extends ConsumerWidget {
  const EntrySheet({required this.item, required this.day, super.key});

  final ActionItem item;
  final DateTime day;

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
    final live = widgetRef.watch(dayItemProvider(item.actionId)) ?? item;
    final entry = widgetRef.watch(dayEntriesProvider).value?[item.actionId];
    final now = widgetRef.watch(todayProvider);
    final result = ItemStatus.resultOf(entry, now);
    final reminder = live.reminderValue;
    final isFuture = day.isAfter(now);
    final isOneOff = item.kind == ActionKind.oneOff;
    final target = item.targetOn(entry);
    final actions = EntrySheetActions(context, widgetRef, item, day);
    return SheetBody([
      EntrySheetHeader(item: item, day: day),
      const Hairline(),
      if (target == null)
        StatusCells(
          isOneOff: isOneOff,
          selected: result ?? ItemStatus.pending,
          future: isFuture,
          onSelect: actions.mark,
        )
      else
        AmountPanel(item: item, day: day, entry: entry, target: target),
      const Hairline(),
      SheetRow(
        icon: reminderIcon,
        caption: item.kind.reminderCaption,
        label: reminder == null ? notSetLabel : reminder.time.format(context),
        onTap: () => actions.editReminder(reminder),
      ),
      SheetRow(
        icon: noteIcon,
        label: entry?.note ?? addNoteLabel,
        onTap: () => actions.editNote(entry?.note),
      ),
      // A number has no status choices, so it is skipped from here.
      if (target != null) ...[
        if (!isOneOff)
          SkipRow(
            selected: result == ItemStatus.skipped,
            onTap: () => actions.mark(ItemStatus.skipped),
          ),
        ResetRow(onTap: actions.reset),
      ],
      SheetRow(
        icon: historyIcon,
        label: 'Activity',
        onTap: () => showActivitySheet(context, live, day),
      ),
      FieldHint(
        futureHint(
          isFuture: isFuture,
          isNumeric: target != null,
          isOneOff: isOneOff,
        ),
        indent: sidePadding,
      ),
      SheetIconBar(
        tabs: isOneOff ? const [HabitTab.edit] : HabitTab.values,
        onSelect: (tab) => actions.open(live, tab),
      ),
    ]);
  }
}
