import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:workmanager/workmanager.dart';

import 'fake_store.dart';

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

// Pro that never ends.
const lifetimePro = {
  'plan': 'lifetime',
  'status': 'active',
  'paidUntil': null,
  'isRenewing': false,
};

// A monthly plan paid until [paidUntil].
Map<String, Object?> monthlyPro(
  DateTime paidUntil, {
  String status = 'active',
  bool isRenewing = false,
}) => {
  'plan': 'monthly',
  'status': status,
  'paidUntil': paidUntil.toIso8601String(),
  'isRenewing': isRenewing,
};

// Keeps the names of the background tasks, which Android never runs here.
class _FakeWorkmanager extends WorkmanagerPlatform {
  _FakeWorkmanager(this.calls);

  final List<MethodCall> calls;

  @override
  Future<void> initialize(
    Function callbackDispatcher, {
    bool isInDebugMode = false,
  }) async {}

  @override
  Future<void> registerOneOffTask(
    String uniqueName,
    String taskName, {
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    OutOfQuotaPolicy? outOfQuotaPolicy,
    ForegroundServiceConfig? foregroundServiceConfig,
    bool expedited = false,
  }) async => calls.add(MethodCall('registerOneOffTask', uniqueName));

  @override
  Future<void> registerPeriodicTask(
    String uniqueName,
    String taskName, {
    Duration? frequency,
    Duration? flexInterval,
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingPeriodicWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    ForegroundServiceConfig? foregroundServiceConfig,
  }) async => calls.add(MethodCall('registerPeriodicTask', uniqueName));
}

// The Android side of the notifications and the Keystore: what is planned, what is on screen and what is kept. A new one is made before every test (flutter_test_config.dart).
late FakePhone fakePhone;

class FakePhone {
  FakePhone() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(_plugin, _answer)
      ..setMockMethodCallHandler(_storage, _answerStorage)
      ..setMockMethodCallHandler(phoneChannel, _answer)
      ..setMockMethodCallHandler(alarmChannel, _answer)
      ..setMockMethodCallHandler(SystemChannels.platform, _answer)
      ..setMockMethodCallHandler(const MethodChannel('home_widget'), _answer)
      ..setMockMethodCallHandler(
        MethodChannel(internetChannel.name),
        (_) async => null,
      );
    // Its first use picks the platform of this computer, so the fake comes after.
    Workmanager();
    WorkmanagerPlatform.instance = _FakeWorkmanager(calls);
  }

  final calls = <MethodCall>[];
  final store = FakeStore();
  final _planned = <int, Map<Object?, Object?>>{};
  // Id to channel id.
  final shown = <int, String>{};
  // The permission, and what the user answers when asked for it.
  bool isAllowed = true;
  bool allowsWhenAsked = true;
  // How often the user refused. Android shows its question at most twice.
  int refusals = 0;
  String? blockedChannel;
  // False when Android refuses to plan one more.
  bool canPlan = true;
  // False when the user turned exact alarms off, which only Android 12 allows.
  bool canPlanExact = true;
  // What is in the Keystore, and whether it can change. The account has Pro unless a test says otherwise.
  final stored = <String, String>{'entitlement': jsonEncode(lifetimePro)};
  bool canStore = true;

  // The plan kept on the phone, none for a Free user.
  set plan(Map<String, Object?>? plan) => plan == null
      ? stored.remove('entitlement')
      : stored['entitlement'] = jsonEncode(plan);

  List<AppNotification> get planned => [
    for (final request in _planned.values)
      AppNotification.fromPayload(request['payload']! as String),
  ];

  List<Object?> argumentsOf(String method) => [
    for (final call in calls)
      if (call.method == method) call.arguments,
  ];

  // Android tells the open app that the internet came or went.
  Future<void> setOnline({required bool isOnline}) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            internetChannel.name,
            internetChannel.codec.encodeSuccessEnvelope(isOnline),
            null,
          );

  Future<String?> _answerStorage(MethodCall call) async {
    final request = call.arguments as Map<Object?, Object?>;
    final key = request['key']! as String;
    if (call.method == 'read') return stored[key];
    if (!canStore) throw PlatformException(code: 'Keystore');
    if (call.method == 'delete') return stored.remove(key);
    stored[key] = request['value']! as String;
    return null;
  }

  Future<Object?> _answer(MethodCall call) async {
    calls.add(call);
    switch (call.method) {
      case 'zonedSchedule':
        if (!canPlan) throw PlatformException(code: 'refused');
        final request = call.arguments as Map<Object?, Object?>;
        final details = request['platformSpecifics']! as Map<Object?, Object?>;
        if (!canPlanExact &&
            details['scheduleMode'] !=
                AndroidScheduleMode.inexactAllowWhileIdle.name) {
          throw PlatformException(code: 'exact_alarms_not_permitted');
        }
        _planned[request['id']! as int] = request;
      case 'cancel':
        final notificationId = (call.arguments as Map<Object?, Object?>)['id'];
        _planned.remove(notificationId);
        shown.remove(notificationId);
      case 'pendingNotificationRequests':
        return [..._planned.values];
      case 'getActiveNotifications':
        return [
          for (final MapEntry(:key, :value) in shown.entries)
            {'id': key, 'channelId': value},
        ];
      case 'requestNotificationsPermission':
        if (!isAllowed && refusals < 2) {
          isAllowed = allowsWhenAsked;
          if (!isAllowed) refusals++;
        }
        return isAllowed;
      case 'areNotificationsEnabled':
        return isAllowed;
      case 'canScheduleExactNotifications':
        return canPlanExact;
      case 'canAskAgain':
        return refusals == 1;
      case 'getNotificationChannels':
        return [
          for (final channel in NotificationChannel.values)
            {
              'id': channel.channelId,
              'name': channel.label,
              'showBadge': true,
              'importance':
                  (channel.channelId == blockedChannel
                          ? Importance.none
                          : Importance.high)
                      .value,
              'bypassDnd': false,
              'playSound': false,
              'enableLights': false,
              'enableVibration': true,
              'ledColor': 0,
            },
        ];
      case 'initialize':
        return true;
    }
    return null;
  }
}
