import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:material_ui/material_ui.dart';

// Today's date for screens that stay open: it moves on at midnight, so a screen left open overnight shows the new day. Android can hold timers back while the phone sleeps, so it is checked again when the app comes back to the front.
final todayProvider = Provider<DateTime>((providerRef) {
  final day = today();
  final midnight = Timer(
    DateUtils.addDaysToDate(day, 1).difference(clock.now()),
    providerRef.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(
    onResume: () {
      if (today() != day) providerRef.invalidateSelf();
    },
  );
  providerRef.onDispose(() {
    midnight.cancel();
    lifecycle.dispose();
  });
  return day;
});
