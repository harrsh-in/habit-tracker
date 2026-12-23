import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// The current minute, for screens that stay open. Android can hold timers back while the phone sleeps, so it is read again when the app comes back to the front.
final nowProvider = Provider<DateTime>((providerRef) {
  final now = clock.now();
  final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  final nextMinute = Timer(
    minute.add(const Duration(minutes: 1)).difference(now),
    providerRef.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(onResume: providerRef.invalidateSelf);
  providerRef.onDispose(() {
    nextMinute.cancel();
    lifecycle.dispose();
  });
  return minute;
});
