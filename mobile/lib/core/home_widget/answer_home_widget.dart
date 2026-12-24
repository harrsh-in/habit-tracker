import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/core/write_in_background.dart';

// Android runs this for a tap on the widget, like `answerInBackground` for a notification, and for a new time zone (AndroidManifest.xml). The engine stays for the next tap, so quick taps wait for each other here.
// coverage:ignore-start
Future<void> _last = Future.value();

@pragma('vm:entry-point')
Future<void> answerHomeWidget(Uri? uri) => _last = _last.whenComplete(() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await startUsageData(await readConsent());
  await answerWidgetTap(AppDatabase(), uri);
});
// coverage:ignore-end

// Saves the status that TodayWidget.kt put in [uri]. Without one the day or the time zone is new, and only `syncPhone` has to run. After a failed save the widget goes back to what is stored.
Future<void> answerWidgetTap(AppDatabase database, Uri? uri) =>
    writeInBackground(database, () async {
      if (uri?.queryParameters case {
        'item': final actionId,
        'day': final day,
        'status': final status,
      }) {
        logEvent('widget_marked', {'status': status});
        try {
          await saveEntry(
            database,
            actionId,
            DateTime.parse(day),
            status: ItemStatus.values.byName(status),
          );
        } on Exception catch (error, stack) {
          reportError(error, stack);
        }
      }
    });
