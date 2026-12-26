import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/http_client.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/sync/app_in_front.dart';
import 'package:nudge/core/sync/sync_in_background.dart';
import 'package:nudge/core/sync/sync_triggers.dart';
import 'package:nudge/features/download/download_screen.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase, tapAndLoad;

void main() {
  // By type, as the title says when it does not work.
  final screen = find.byType(DownloadScreen);

  // Logged in, with no data of the account yet and no internet.
  Future<ProviderContainer> pumpOffline(WidgetTester tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true, locks: true);
    fakeServer.isReachable = false;
    container.listen(syncTriggersProvider, (_, _) {});
    await loadDatabase(tester);
    return container;
  }

  void changeState(WidgetTester tester, List<AppLifecycleState> states) {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
  }

  testWidgets('nothing else shows until the first download ends', (
    tester,
  ) async {
    await pumpOffline(tester);
    expect(
      find.descendant(
        of: find.byType(DownloadScreen),
        matching: find.text(AuthFailure.offline.message),
      ),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(screen, findsOneWidget);

    fakeServer.isReachable = true;
    await tapAndLoad(tester, find.text('Try again'));
    expect(screen, findsNothing);
  });

  testWidgets('it says how far back the data has come', (tester) async {
    await pumpAccount(tester, isLoggedIn: true, locks: true);
    await tester.runAsync(
      () => accountDatabase
          .into(accountDatabase.syncOwners)
          .insert(
            SyncOwnersCompanion.insert(
              userId: testAccount.userId,
              change: 1,
              missingBefore: const Value('2025-03-12'),
            ),
          ),
    );
    await loadDatabase(tester);
    expect(find.text('Everything since Mar 12, 2025 is here'), findsOneWidget);
  });

  testWidgets('the lines run on their own, and take a new theme', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true, locks: true);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pump(dashDuration ~/ 2);
    expect(screen, findsOneWidget);
  });

  testWidgets('a log out leaves the data of the phone', (tester) async {
    final container = await pumpOffline(tester);
    await addHabit(tester);
    await tapAndLoad(tester, find.text('Log out and use offline'));
    expect(screen, findsNothing);
    expect(container.read(accountProvider).value, isNull);
    expect(await countItems(tester), 1);
  });

  testWidgets('a hidden app leaves the download to the background task', (
    tester,
  ) async {
    await pumpOffline(tester);
    changeState(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    expect(fakePhone.argumentsOf('registerOneOffTask'), ['sync']);
    fakeServer
      ..isReachable = true
      ..requests.clear();
    await tester.pump(const Duration(minutes: 1));
    expect(fakeServer.requests, isEmpty);

    changeState(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await loadDatabase(tester);
    expect(screen, findsNothing);
  });

  testWidgets('a hidden app hands over only what is not sent', (tester) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    await tester.pump(syncDelay);
    changeState(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    await loadDatabase(tester);
    expect(fakePhone.argumentsOf('registerOneOffTask'), isEmpty);
    changeState(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await loadDatabase(tester);
    fakeServer.isReachable = false;
    await addHabit(tester);
    changeState(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    await loadDatabase(tester);
    expect(fakePhone.argumentsOf('registerOneOffTask'), ['sync']);
  });

  test('the background task says whether it finished', () async {
    fakePhone.stored['account'] = jsonEncode(testAccount);
    final server = FakeServer();
    Future<bool> run() async {
      final database = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          httpClientProvider.overrideWithValue(server.client),
        ],
      );
      addTearDown(container.dispose);
      return finishSync(container);
    }

    expect(await run(), isTrue);
    expect(server.requests, isNotEmpty);
    server.isReachable = false;
    expect(await run(), isFalse);
    // In front, the app does it.
    setAppInFront(isInFront: true);
    addTearDown(() => setAppInFront(isInFront: false));
    server.requests.clear();
    expect(await run(), isTrue);
    expect(server.requests, isEmpty);
  });
}
