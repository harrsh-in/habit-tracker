import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/notifications/notification_sync_provider.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/sync/sync_triggers.dart';
import 'package:nudge/features/download/download_screen.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'habit_fixtures.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase, resumeApp;

void main() {
  Iterable<String> paths() => [
    for (final request in fakeServer.requests) request.url.path,
  ];

  Future<void> refresh(WidgetTester tester, ProviderContainer container) async {
    container.read(entitlementProvider.notifier).refresh().ignore();
    await loadDatabase(tester);
  }

  testWidgets('without Pro nothing syncs and nothing is downloaded', (
    tester,
  ) async {
    fakePhone.stored.remove('entitlement');
    final container = await pumpAccount(tester, isLoggedIn: true, locks: true);
    fakeServer.answers[planPath] = planAnswer(null);
    container.listen(syncTriggersProvider, (_, _) {});
    await loadDatabase(tester);
    expect(fakeServer.requests, isEmpty);
    expect(fakeServer.planReads, isNotEmpty);
    expect(find.byType(DownloadScreen), findsNothing);

    // Back in front, the app hears that the account has Pro by now.
    fakeServer.answers[planPath] = planAnswer(lifetimePro);
    resumeApp(tester);
    await loadDatabase(tester);
    expect(paths(), contains('/sync/pull'));
  });

  testWidgets('a sync refused for Pro reads the plan again', (tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    fakeServer.answers['/sync/pull'] = refusal('PRO_REQUIRED', 403);
    fakeServer.answers[planPath] = planAnswer(null);
    await syncNow(tester, container);

    expect(fakeServer.planReads, hasLength(1));
    expect(fakePhone.stored, isNot(contains('entitlement')));
    expect(container.read(isProProvider), isFalse);
    await syncNow(tester, container);
    expect(paths(), ['/sync/pull']);
  });

  testWidgets('a read that fails keeps the saved plan', (tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    for (final answer in [
      Response('', 500),
      Response('<h1>Hello</h1>', 200),
      Response('{}', 200),
    ]) {
      fakeServer.answers[planPath] = answer;
      await refresh(tester, container);
      expect(fakePhone.stored['entitlement'], jsonEncode(lifetimePro));
    }
  });

  testWidgets('a deleted account ends the login, and says so', (tester) async {
    // Such as one that was not paid in time: its data was never sent.
    fakePhone.stored.remove('entitlement');
    final container = await pumpAccount(tester, isLoggedIn: true);
    await addHabit(tester);
    fakeServer.answers[planPath] = refusal('UNAUTHORIZED', 401);
    await refresh(tester, container);

    expect(container.read(accountProvider).value, isNull);
    expect(find.text(AuthFailure.loggedOut.message), findsOneWidget);
    expect(await countItems(tester), 1);
  });

  testWidgets('an answer for another login is dropped', (tester) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    final answer = Completer<void>();
    fakeServer
      ..delay = answer.future
      ..answers[planPath] = planAnswer(null);
    await refresh(tester, container);
    await container
        .read(accountProvider.notifier)
        .save(testAccount.copyWith(token: 'new.token'));
    answer.complete();
    await loadDatabase(tester);

    expect(fakePhone.stored, contains('entitlement'));
  });

  testWidgets('a login reads the plan before the app shows', (tester) async {
    fakePhone.stored.remove('entitlement');
    await pumpAccount(tester, locks: true);
    fakeServer.answers
      ..['/sign-in/email'] = loggedInAnswer
      ..[planPath] = planAnswer(lifetimePro);
    await openLogIn(tester);
    await submit(tester);

    expect(find.byType(DownloadScreen), findsOneWidget);
  });

  testWidgets('a login plans a daily read of the plan', (tester) async {
    await pumpAccount(tester, syncs: true);
    expect(fakePhone.argumentsOf('registerPeriodicTask'), isEmpty);
    await openLogIn(tester);
    fakeServer.answers['/sign-in/email'] = loggedInAnswer;
    await submit(tester);
    expect(fakePhone.argumentsOf('registerPeriodicTask'), ['daily_sync']);
  });

  testWidgets('Pro ends at midnight with the app open, and locks', (
    tester,
  ) async {
    fakePhone.stored['entitlement'] = jsonEncode(monthlyPro(today()));
    final container = await pumpAccount(tester);
    for (final actionId in ['a', 'b', 'c', 'd', 'e', 'f']) {
      await tester.runAsync(
        () => accountDatabase
            .into(accountDatabase.actions)
            .insert(habitItem().copyWith(actionId: actionId)),
      );
    }
    container.listen(notificationSyncProvider, (_, _) {});
    await loadDatabase(tester);
    Future<int?> countLocks() => tester.runAsync(
      () async =>
          (await accountDatabase.select(accountDatabase.itemLocks).get())
              .length,
    );
    expect(await countLocks(), 0);

    await tester.pump(
      DateUtils.addDaysToDate(today(), 1).difference(clock.now()),
    );
    await loadDatabase(tester);
    expect(await countLocks(), 1);
  });
}
