import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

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
      ..setMockMethodCallHandler(SystemChannels.platform, _answer)
      ..setMockMethodCallHandler(const MethodChannel('home_widget'), _answer)
      ..setMockMethodCallHandler(
        MethodChannel(internetChannel.name),
        (_) async => null,
      );
  }

  final calls = <MethodCall>[];
  final _planned = <int, Map<Object?, Object?>>{};
  // Id to channel id.
  final shown = <int, String>{};
  // The notification that opened the app.
  AppNotification? launch;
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
  // What is in the Keystore, and whether it can change.
  final stored = <String, String>{};
  bool canStore = true;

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

  // Android tells the open app that [notification] was tapped.
  Future<void> tap(AppNotification notification) =>
      open(notification.notificationId, notification.toPayload());

  // The same with any [payload], as another app can send it.
  Future<void> open(int notificationId, String payload) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            _plugin.name,
            _plugin.codec.encodeMethodCall(
              MethodCall(
                'didReceiveNotificationResponse',
                _response(notificationId, payload),
              ),
            ),
            null,
          );

  static Map<String, Object?> _response(int notificationId, String payload) => {
    'notificationId': notificationId,
    'payload': payload,
    'notificationResponseType':
        NotificationResponseType.selectedNotification.index,
  };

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
      case 'getNotificationAppLaunchDetails':
        final notification = launch;
        return {
          'notificationLaunchedApp': notification != null,
          if (notification != null)
            'notificationResponse': _response(
              notification.notificationId,
              notification.toPayload(),
            ),
        };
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
