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
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/features/categories/save_category.dart';
import 'package:nudge/features/create/save_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_firebase.dart';

const _on = ['analytics true', 'crashlytics true', 'performance true'];
const _off = ['analytics false', 'crashlytics false', 'performance false'];

void _sendAll() {
  logEvent('test');
  showScreen('screen ${fakeFirebase.hashCode}');
  reportError(StateError('test'), null);
}

// Starts Firebase with [consent] saved by an earlier run.
Future<void> _start(Consent consent) async {
  if (consent != Consent.notAsked) {
    final lastRun = ProviderContainer();
    await lastRun
        .read(consentProvider.notifier)
        .setConsent(isGranted: consent == Consent.granted);
    lastRun.dispose();
  }
  await startUsageData();
}

void main() {
  late FlutterExceptionHandler? showError;
  setUp(() => showError = FlutterError.onError);
  tearDown(() {
    FlutterError.onError = showError;
    PlatformDispatcher.instance.onError = null;
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  for (final consent in [Consent.notAsked, Consent.denied]) {
    test('nothing is sent while the consent is ${consent.name}', () async {
      await _start(consent);
      _sendAll();

      expect(fakeFirebase.switches, _off);
      expect(fakeFirebase.events, isEmpty);
      expect(fakeFirebase.errors, isEmpty);
    });
  }

  test('a saved yes turns everything on at the start', () async {
    await _start(Consent.granted);
    _sendAll();

    // No delete: these crashes are from after the consent.
    expect(fakeFirebase.switches, _on);
    expect(fakeFirebase.events, isNotEmpty);
    expect(fakeFirebase.errors, hasLength(1));
  });

  test('an answer given while Firebase starts counts', () async {
    final slowStart = Completer<void>();
    fakeFirebase.start = slowStart.future;
    final started = _start(Consent.granted);
    await pumpEventQueue();
    await makeContainer()
        .read(consentProvider.notifier)
        .setConsent(isGranted: false);
    slowStart.complete();
    await started;
    _sendAll();
    expect(fakeFirebase.switches, _off);
    expect(fakeFirebase.events, isEmpty);
  });

  test('usage data that cannot be sent is not an error of the app', () async {
    await _start(Consent.granted);
    fakeFirebase.canSend = false;
    // An error nobody catches would fail this test.
    _sendAll();
    await pumpEventQueue();
    expect(fakeFirebase.errors, isEmpty);
  });

  test('a yes deletes old crashes first, and a no stops at once', () async {
    await _start(Consent.notAsked);
    showScreen('today');
    fakeFirebase.switches.clear();
    final consent = makeContainer().read(consentProvider.notifier);

    await consent.setConsent(isGranted: true);
    expect(fakeFirebase.switches, ['delete reports', ..._on]);
    final (name, parameters) = fakeFirebase.events.single;
    expect(name, 'screen_view');
    expect(parameters, {'screen_name': 'today'});
    expect(await readConsent(), Consent.granted);

    fakeFirebase.switches.clear();
    fakeFirebase.events.clear();
    await consent.setConsent(isGranted: false);
    _sendAll();
    expect(fakeFirebase.switches, _off);
    expect(fakeFirebase.events, isEmpty);
    expect(fakeFirebase.errors, isEmpty);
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
    'without google-services.json the answer is kept and nothing is sent',
    () async {
      fakeFirebase.hasSettings = false;
      await _start(Consent.notAsked);
      await makeContainer()
          .read(consentProvider.notifier)
          .setConsent(isGranted: true);
      _sendAll();

      expect(await readConsent(), Consent.granted);
      expect(fakeFirebase.switches, isEmpty);
      expect(fakeFirebase.events, isEmpty);
    },
  );

  test(
    'errors nobody caught are sent, an exception without its text',
    () async {
      final shown = <Object>[];
      FlutterError.onError = (details) => shown.add(details.exception);
      await _start(Consent.granted);

      const exception = FormatException('Secret');
      FlutterError.reportError(const FlutterErrorDetails(exception: exception));
      final isHandled = PlatformDispatcher.instance.onError?.call(
        StateError('No element'),
        StackTrace.current,
      );

      expect(shown, [exception]);
      expect(isHandled, isFalse);
      expect(fakeFirebase.errors, [
        (text: 'FormatException', isFatal: true),
        (text: 'Bad state: No element', isFatal: true),
      ]);
    },
  );

  test('events never hold a text of the user or a category', () async {
    await _start(Consent.granted);
    fakeFirebase.events.clear();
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

    expect(
      [for (final (name, _) in fakeFirebase.events) name],
      ['category_created', 'item_created', 'status_changed', 'note_changed'],
    );
    for (final text in ['Secret', 'health', item.actionId]) {
      expect('${fakeFirebase.events}', isNot(contains(text)));
    }
  });
}
