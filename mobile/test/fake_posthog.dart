import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The PostHog side of the phone: what was switched and what was sent. Make a new one before every test.
class FakePostHog {
  FakePostHog() {
    postHogToken = 'phc_test';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('posthog_flutter'),
          _answer,
        );
    // The app keeps the switch and the open screen in memory, so they would stay for the next test.
    addTearDown(() {
      showScreen(null);
      return setCollecting(isOn: false);
    });
  }

  // PostHog takes until then to start.
  Future<void>? start;
  // False when nothing can be sent.
  bool canSend = true;
  Map<Object?, Object?>? settings;
  // Every start and stop, in order.
  final switches = <String>[];
  final events = <(String, Map<Object?, Object?>)>[];
  final logs = <Map<Object?, Object?>>[];

  Future<Object?> _answer(MethodCall call) async {
    final arguments = call.arguments;
    switch (call.method) {
      case 'setup':
        settings = arguments as Map<Object?, Object?>;
        switches.add(call.method);
        await start;
      case 'captureLog':
        logs.add(arguments as Map<Object?, Object?>);
      case 'reset' || 'close':
        switches.add(call.method);
      // The phone builds each event and hands it back, so the app can change it.
      case 'buildEvent':
        final event = arguments as Map<Object?, Object?>;
        return {...event, 'event': event['eventName'], 'uuid': 'event'};
      case 'sendBuiltEvent':
        if (!canSend) throw PlatformException(code: 'refused');
        final event = arguments as Map<Object?, Object?>;
        events.add((
          event['event']! as String,
          event['properties']! as Map<Object?, Object?>,
        ));
    }
    return null;
  }
}
