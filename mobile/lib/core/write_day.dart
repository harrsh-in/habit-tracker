import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/save_or_tell.dart';

// The writes of a day that both sheets make. They take the messenger and the database, as the widget that asked is often gone by then.
Future<bool> markDay(
  ScaffoldMessengerState messenger,
  AppDatabase database, {
  required String actionId,
  required DateTime day,
  required ItemStatus status,
}) => saveOrTell(
  messenger,
  () => saveEntry(database, actionId, day, status: status),
);

Future<bool> resetDay(
  ScaffoldMessengerState messenger,
  AppDatabase database, {
  required String actionId,
  required DateTime day,
}) => saveOrTell(messenger, () => resetEntry(database, actionId, day));
