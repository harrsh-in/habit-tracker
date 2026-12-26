import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/open_item.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/widgets/reminder_dialog.dart';
import 'package:nudge/core/write_day.dart';
import 'package:nudge/features/today/note_dialog.dart';
import 'package:nudge/features/today/set_reminder.dart';

// What a tap in the entry sheet of [item] on [day] does.
class EntrySheetActions {
  EntrySheetActions(this.context, this.widgetRef, this.item, this.day);

  final BuildContext context;
  final WidgetRef widgetRef;
  final ActionItem item;
  final DateTime day;

  // A mark and a reset close the sheet at once and do not wait for the save, as a second tap during it would close the screen below too.
  void mark(ItemStatus status) {
    unawaited(
      markDay(
        ScaffoldMessenger.of(context),
        widgetRef.read(databaseProvider),
        actionId: item.actionId,
        day: day,
        status: status,
      ),
    );
    Navigator.pop(context);
  }

  void reset() {
    unawaited(
      resetDay(
        ScaffoldMessenger.of(context),
        widgetRef.read(databaseProvider),
        actionId: item.actionId,
        day: day,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> editNote(String? note) async {
    final text = await showNoteDialog(context, initial: note);
    if (text == null || !context.mounted) return;
    await _save(
      (database) => saveEntry(
        database,
        item.actionId,
        day,
        note: Value(text.isEmpty ? null : text),
      ),
    );
  }

  Future<void> editReminder(ReminderValue? current) async {
    final value = await showReminderDialog(context, initial: current);
    if (value == null || !context.mounted) return;
    await _save((database) => setReminder(database, item.actionId, value));
  }

  // Closes the sheet, then opens [live] full screen on [tab].
  void open(ActionItem live, HabitTab tab) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    unawaited(openItem(router, live, tab));
  }

  Future<bool> _save(Future<void> Function(AppDatabase database) write) {
    final database = widgetRef.read(databaseProvider);
    return saveOrTell(ScaffoldMessenger.of(context), () => write(database));
  }
}
