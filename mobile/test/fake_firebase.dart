import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_crashlytics_platform_interface/firebase_crashlytics_platform_interface.dart';
import 'package:firebase_performance_platform_interface/firebase_performance_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The Firebase side: what was switched and what was sent. A new one is made before every test (flutter_test_config.dart).
late FakeFirebase fakeFirebase;

class FakeFirebase {
  FakeFirebase() {
    MethodChannelFirebase.appInstances.clear();
    MethodChannelFirebase.isCoreInitialized = false;
    TestFirebaseCoreHostApi.setUp(_Core());
    FirebaseAnalyticsPlatform.instance = _Analytics();
    FirebaseCrashlyticsPlatform.instance = _Crashlytics();
    FirebasePerformancePlatform.instance = _Performance();
  }

  // False for a build without google-services.json.
  bool hasSettings = true;
  // Firebase takes until then to start.
  Future<void>? start;
  // False when nothing can be sent, such as with broken Play services.
  bool canSend = true;
  // Every switch and delete, in order.
  final switches = <String>[];
  final events = <(String, Map<String, Object?>?)>[];
  final errors = <({String text, bool isFatal})>[];
}

class _Core extends MockFirebaseApp {
  @override
  Future<List<CoreInitializeResponse>> initializeCore() async => [];

  @override
  Future<CoreFirebaseOptions> optionsFromResource() async {
    if (!fakeFirebase.hasSettings) throw PlatformException(code: 'missing');
    return super.optionsFromResource();
  }

  @override
  Future<CoreInitializeResponse> initializeApp(
    String appName,
    CoreFirebaseOptions initializeAppRequest,
  ) async {
    await fakeFirebase.start;
    final response = await super.initializeApp(appName, initializeAppRequest);
    return CoreInitializeResponse(
      name: response.name,
      options: response.options,
      pluginConstants: {
        'plugins.flutter.io/firebase_crashlytics': {
          'isCrashlyticsCollectionEnabled': false,
        },
      },
    );
  }
}

// The Firebase plugins keep the first fake they meet, so these write to the current [fakeFirebase].
class _Analytics extends FirebaseAnalyticsPlatform {
  @override
  FirebaseAnalyticsPlatform delegateFor({
    required FirebaseApp app,
    Map<String, dynamic>? webOptions,
  }) => this;

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async =>
      fakeFirebase.switches.add('analytics $enabled');

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {
    if (!fakeFirebase.canSend) throw PlatformException(code: 'refused');
    fakeFirebase.events.add((name, parameters));
  }
}

class _App extends Fake implements FirebaseApp {}

class _Crashlytics extends FirebaseCrashlyticsPlatform {
  _Crashlytics() : super(appInstance: _App());

  @override
  FirebaseCrashlyticsPlatform setInitialValues({
    required bool isCrashlyticsCollectionEnabled,
  }) => this;

  @override
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async =>
      fakeFirebase.switches.add('crashlytics $enabled');

  @override
  Future<void> deleteUnsentReports() async =>
      fakeFirebase.switches.add('delete reports');

  @override
  Future<void> recordError({
    required String exception,
    required String information,
    required String? reason,
    bool fatal = false,
    String? buildId,
    List<String> loadingUnits = const [],
    List<Map<String, String>>? stackTraceElements,
  }) async {
    if (!fakeFirebase.canSend) throw PlatformException(code: 'refused');
    fakeFirebase.errors.add((text: exception, isFatal: fatal));
  }
}

class _Performance extends FirebasePerformancePlatform {
  @override
  FirebasePerformancePlatform delegateFor({required FirebaseApp app}) => this;

  @override
  Future<void> setPerformanceCollectionEnabled(bool enabled) async =>
      fakeFirebase.switches.add('performance $enabled');
}
