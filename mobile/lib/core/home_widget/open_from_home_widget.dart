import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/day/watch_day_entries.dart';
import 'package:nudge/core/day/watch_day_items.dart';
import 'package:nudge/core/edit_amount.dart';
import 'package:nudge/core/router.dart';

// Asks for the number of each numeric item tapped on the widget (`nudge://log?id=`, TodayWidget.kt), also of the one that opened the app.
void openFromHomeWidget(ProviderContainer container) => HomeWidget.launches(
  (uri) => uri.host == 'log' ? uri.queryParameters['id'] : null,
).listen((actionId) => unawaited(_askAmount(container, actionId)));

// Another app can send any id, so one that is not a numeric item of today does nothing.
Future<void> _askAmount(ProviderContainer container, String actionId) async {
  final database = container.read(databaseProvider);
  final day = today();
  final (items, entries) = await (
    watchDayItems(database, date: day, today: day).first,
    watchDayEntries(database, day).first,
  ).wait;
  final entry = entries[actionId];
  final item = items.where((item) => item.actionId == actionId).firstOrNull;
  final target = entry?.target ?? item?.target;
  // The router can open a dialog only once the first screen is there.
  await WidgetsBinding.instance.endOfFrame;
  final context = container
      .read(routerProvider)
      .routerDelegate
      .navigatorKey
      .currentContext;
  if (item == null || target == null || context == null || !context.mounted) {
    return;
  }
  await editAmount(
    context,
    database,
    item: item,
    day: day,
    entry: entry,
    target: target,
  );
}
