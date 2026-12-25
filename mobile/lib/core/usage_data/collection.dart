import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nudge/core/usage_data/usage_event.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

export 'package:nudge/core/usage_data/usage_event.dart';

// The only file that sends anything to PostHog. Never pass a text the user typed, a category or an id: the consent prompt and web/public/privacy.html promise that PostHog never gets them.

// Given to the build (docs/release.md). A debug build, or one without the token, sends nothing.
@visibleForTesting
String postHogToken = kDebugMode
    ? ''
    : const String.fromEnvironment('POSTHOG_PROJECT_TOKEN');

// True only while the user agrees and PostHog runs. Nothing is sent otherwise.
var _isCollecting = false;
bool get isCollecting => _isCollecting;

// The open screen. Kept, so it is sent when the collection starts while it is open.
String? _screen;

// PostHog is set up only after a yes, so nothing of it runs before that.
Future<void> setCollecting({required bool isOn}) async {
  if (isOn == _isCollecting || postHogToken.isEmpty) return;
  // Before the first await, so a no given while PostHog starts still stops it.
  _isCollecting = isOn;
  if (!isOn) {
    // Reset replaces the random ID. Close stops the SDK: an opt-out alone would keep its upload queue running.
    await Posthog().reset();
    return Posthog().close();
  }
  final config = PostHogConfig(postHogToken, beforeSend: [_removeErrorText])
    // Fixed, because the SDK falls back to the servers in the United States without it.
    ..host = 'https://eu.i.posthog.com'
    // Each event goes out at once, so almost nothing is left to send when the user turns sharing off.
    ..flushAt = 1
    // Not used, so no requests for them.
    ..preloadFeatureFlags = false
    ..surveys = false
    ..logsConfig.flushAt = 1;
  // No `captureNativeCrashes`: its first run also sends crashes from before the consent, which Android still holds.
  config.errorTrackingConfig
    ..captureFlutterErrors = true
    ..capturePlatformDispatcherErrors = true
    ..captureIsolateErrors = true
    ..captureNativeExceptions = true;
  await Posthog().setup(config);
  _sendScreen();
}

// The text of an error can hold what the user typed, such as the values of a failed database write. Its type and the place in the code are enough to find the problem.
PostHogEvent _removeErrorText(PostHogEvent event) {
  event.properties?.remove('flutter_error_details');
  if (event.properties?[r'$exception_list'] case final List<Object?> errors) {
    for (final error in errors.whereType<Map<Object?, Object?>>()) {
      error['value'] = 'Removed for privacy';
    }
  }
  return event;
}

// What cannot be sent is dropped, here and below. As an uncaught error it would count as a crash of the app and be sent again.
void logEvent(UsageEvent event, [Map<String, Object> properties = const {}]) {
  if (!_isCollecting) return;
  Posthog()
      .capture(eventName: event.eventName, properties: properties)
      .ignore();
}

// A line for PostHog Logs: what the app did on its own, so a problem can be followed later. [message] is a fixed text, and the rule at the top holds for [details] too.
void logLine(
  String message,
  Map<String, Object> details, {
  bool isProblem = false,
}) {
  if (!_isCollecting) return;
  Posthog()
      .captureLog(
        body: message,
        level: isProblem ? PostHogLogSeverity.warn : PostHogLogSeverity.info,
        attributes: details,
      )
      .ignore();
}

void showScreen(String? name) {
  if (name == _screen) return;
  _screen = name;
  _sendScreen();
}

void _sendScreen() {
  if (_screen case final screen? when _isCollecting) {
    Posthog().screen(screenName: screen).ignore();
  }
}

// For an error the app caught. PostHog gets the uncaught ones on its own.
void reportError(Object error, StackTrace? stack) {
  if (!_isCollecting) return;
  Posthog().captureException(error: error, stackTrace: stack).ignore();
}
