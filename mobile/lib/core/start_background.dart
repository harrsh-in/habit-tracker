import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';

// What every entry point that Android runs apart from the app does first. It needs the phone's plugins, so no test on the computer can run it.
// coverage:ignore-start
Future<void> startBackground() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await startUsageData();
}
// coverage:ignore-end
