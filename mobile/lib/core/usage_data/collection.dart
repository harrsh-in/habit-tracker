import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';

// The only file that sends anything to Firebase. Never pass a text the user typed or a category: the consent prompt and web/public/privacy.html promise that Firebase never gets them.

// True only while the user agrees and Firebase runs. Nothing is sent otherwise.
var _isCollecting = false;

// The open screen. Kept, so it is sent when the collection starts while it is open.
String? _screen;

// Turns every Firebase SDK on or off. They remember it for the next launch. A build without google-services.json has no Firebase app and collects nothing.
Future<void> setCollecting({required bool isOn}) async {
  _isCollecting = false;
  if (Firebase.apps.isEmpty) return;
  await Future.wait([
    FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(isOn),
    FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(isOn),
    FirebasePerformance.instance.setPerformanceCollectionEnabled(isOn),
  ]);
  _isCollecting = isOn;
  _sendScreen();
}

// Crashlytics keeps crashes on the phone while it is off, and would send them once it is on. Only works while it is off.
Future<void> deleteUnsentReports() async {
  if (Firebase.apps.isEmpty) return;
  await FirebaseCrashlytics.instance.deleteUnsentReports();
}

// What cannot be sent is dropped, here and below. As an uncaught error it would count as a crash of the app and be sent again.
void logEvent(String name, [Map<String, Object>? parameters]) {
  if (!_isCollecting) return;
  FirebaseAnalytics.instance
      .logEvent(name: name, parameters: parameters)
      .ignore();
}

void showScreen(String? name) {
  if (name == _screen) return;
  _screen = name;
  _sendScreen();
}

void _sendScreen() {
  if (!_isCollecting) return;
  FirebaseAnalytics.instance.logScreenView(screenName: _screen).ignore();
}

// The text of an exception can hold what the user typed, such as the values of a failed database write, so only its type is sent.
void reportError(Object error, StackTrace? stack, {bool isFatal = false}) {
  if (!_isCollecting) return;
  FirebaseCrashlytics.instance
      .recordError(
        error is Exception ? error.runtimeType : error,
        stack,
        printDetails: false,
        fatal: isFatal,
      )
      .ignore();
}
