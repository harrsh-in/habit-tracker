import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// The current minute, for screens that stay open. Android can hold timers back while the phone sleeps, so it is read again when the app comes back to the front.
final nowProvider = Provider<DateTime>((providerRef) {
  final now = clock.now();
  // Taken off [now], as a new DateTime of the same hour and minute can be an hour earlier when summer time ends.
  final passed = Duration(
    seconds: now.second,
    milliseconds: now.millisecond,
    microseconds: now.microsecond,
  );
  final nextMinute = Timer(
    const Duration(minutes: 1) - passed,
    providerRef.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(onResume: providerRef.invalidateSelf);
  providerRef.onDispose(() {
    nextMinute.cancel();
    lifecycle.dispose();
  });
  return now.subtract(passed);
});
