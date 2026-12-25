import 'dart:async';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/log_app_state.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/features/categories/save_category.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_posthog.dart';
import 'habit_fixtures.dart';

const _on = ['setup'];
const _off = ['reset', 'close'];

void main() {
  late FakePostHog postHog;
  late FlutterExceptionHandler? showError;
  setUp(() {
    postHog = FakePostHog();
    showError = FlutterError.onError;
  });
  tearDown(() {
    FlutterError.onError = showError;
    PlatformDispatcher.instance.onError = null;
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  // Starts PostHog with [consent] saved by an earlier run.
  Future<void> start(Consent consent) async {
    if (consent != Consent.notAsked) {
      final token = postHogToken;
      postHogToken = '';
      await makeContainer()
          .read(consentProvider.notifier)
          .setConsent(isGranted: consent == Consent.granted);
      postHogToken = token;
    }
    await startUsageData();
  }

  Future<void> sendAll() {
    logEvent(UsageEvent.feedbackOpened);
    showScreen('screen ${postHog.hashCode}');
    reportError(StateError('test'), null);
    return pumpEventQueue();
  }

  List<String> sent() => [for (final (name, _) in postHog.events) name];

  for (final consent in [Consent.notAsked, Consent.denied]) {
    test('nothing is sent while the consent is ${consent.name}', () async {
      await start(consent);
      await sendAll();

      expect(postHog.switches, isEmpty);
      expect(postHog.events, isEmpty);
    });
  }

  test('a saved yes starts PostHog in the European Union', () async {
    await start(Consent.granted);
    await sendAll();

    expect(postHog.switches, _on);
    expect(postHog.settings?['host'], 'https://eu.i.posthog.com');
    expect(
      sent(),
      unorderedEquals(['feedback_opened', r'$screen', r'$exception']),
    );
  });

  test('an answer given while PostHog starts counts', () async {
    final slowStart = Completer<void>();
    postHog.start = slowStart.future;
    final started = start(Consent.granted);
    await pumpEventQueue();
    final answered = makeContainer()
        .read(consentProvider.notifier)
        .setConsent(isGranted: false);
    await pumpEventQueue();
    slowStart.complete();
    await (started, answered).wait;
    await sendAll();
    expect(postHog.switches, [..._on, ..._off]);
    expect(postHog.events, isEmpty);
  });

  test('usage data that cannot be sent is not an error of the app', () async {
    await start(Consent.granted);
    postHog.canSend = false;
    // An error nobody catches would fail this test.
    await sendAll();
    expect(postHog.events, isEmpty);
  });

  test('a yes sends the open screen, and a no stops at once', () async {
    await start(Consent.notAsked);
    showScreen('today');
    final consent = makeContainer().read(consentProvider.notifier);

    await consent.setConsent(isGranted: true);
    await pumpEventQueue();
    expect(postHog.switches, _on);
    expect(sent(), [r'$screen', 'usage_sharing_enabled']);
    for (final (_, properties) in postHog.events) {
      expect(properties, {r'$screen_name': 'today'});
    }
    expect(await readConsent(), Consent.granted);

    postHog.switches.clear();
    postHog.events.clear();
    await consent.setConsent(isGranted: false);
    await sendAll();
    expect(postHog.switches, _off);
    expect(postHog.events, isEmpty);
    expect(await readConsent(), Consent.denied);
  });

  test(
    'an answer is kept with its time and policy, and a new policy asks again',
    () async {
      final preferences = SharedPreferencesAsync();
      await withClock(
        Clock.fixed(DateTime.utc(2026, 12, 23, 9)),
        () => makeContainer()
            .read(consentProvider.notifier)
            .setConsent(isGranted: true),
      );
      final key = (await preferences.getKeys()).single;
      final answer = ['granted', '$policyVersion', '2026-12-23T09:00:00.000Z'];
      expect(await preferences.getStringList(key), answer);

      await preferences.setStringList(key, [
        'granted',
        '${policyVersion - 1}',
        answer.last,
      ]);
      expect(await readConsent(), Consent.notAsked);
    },
  );

  test(
    'without the PostHog token the answer is kept and nothing is sent',
    () async {
      postHogToken = '';
      await start(Consent.granted);
      await sendAll();

      expect(await readConsent(), Consent.granted);
      expect(postHog.switches, isEmpty);
      expect(postHog.events, isEmpty);
    },
  );

  test('errors nobody caught are sent without their text', () async {
    final shown = <Object>[];
    FlutterError.onError = (details) => shown.add(details.exception);
    await start(Consent.granted);

    const exception = FormatException('Secret');
    FlutterError.reportError(const FlutterErrorDetails(exception: exception));
    final isHandled = PlatformDispatcher.instance.onError?.call(
      StateError('Secret'),
      StackTrace.current,
    );

    expect(shown, [exception]);
    expect(isHandled, isFalse);
    await pumpEventQueue();
    expect(sent(), [r'$exception', r'$exception']);
    final reports = '${postHog.events}';
    expect(reports, contains('FormatException'));
    expect(reports, contains('StateError'));
    expect(reports, isNot(contains('Secret')));
  });

  test('each start logs how the app is set up, only after a yes', () async {
    final database = await habitDatabase();
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    Future<void> log() async {
      await logAppState(container, startTime: const Duration(seconds: 1));
      await pumpEventQueue();
    }

    await log();
    expect(postHog.events, isEmpty);

    await start(Consent.granted);
    await log();
    final (name, properties) = postHog.events.last;
    expect(name, 'app_state');
    expect(properties, {
      'habit_count': 1,
      'recurring_task_count': 0,
      'task_count': 0,
      'numeric_count': 0,
      'notification_count': 0,
      'alarm_count': 0,
      'is_logged_in': false,
      'has_notification_access': true,
      'has_overview': true,
      'has_haptics': true,
      'snooze_minutes': 10,
      'theme': 'system',
      'start_milliseconds': 1000,
    });
  });

  test('events never hold a text of the user or a category', () async {
    await start(Consent.granted);
    await pumpEventQueue();
    postHog.events.clear();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await saveCategory(
      database,
      name: 'Secret',
      icon: 'Secret',
      color: Colors.red,
    );
    await saveAction(
      database,
      title: 'Secret',
      kind: ActionKind.habit,
      start: today(),
      priority: defaultPriority,
      categoryId: 'health',
      recurrence: const Recurrence(),
      target: 5,
      unit: 'Secret',
    );
    final item = await database.select(database.actions).getSingle();
    await saveEntry(
      database,
      item.actionId,
      today(),
      status: ItemStatus.done,
      note: const Value('Secret'),
    );

    await pumpEventQueue();
    expect(sent(), [
      'category_created',
      'item_created',
      'status_changed',
      'note_changed',
    ]);
    for (final text in ['Secret', 'health', item.actionId]) {
      expect('${postHog.events}', isNot(contains(text)));
    }
  });
}
