import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/sync/sync_provider.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase, tapAndLoad;

const _pull = '/sync/pull';
const _push = '/sync/push';

void main() {
  // The paths asked for since the last call.
  List<String> takePaths() {
    final paths = [for (final request in fakeServer.requests) request.url.path];
    fakeServer.requests.clear();
    return paths;
  }

  Future<void> wait(WidgetTester tester, Duration duration) async {
    await tester.pump(duration);
    await loadDatabase(tester);
  }

  testWidgets('nothing is sent without a login', (tester) async {
    await pumpAccount(tester, syncs: true);
    await addHabit(tester);
    await wait(tester, syncDelay);
    expect(takePaths(), isEmpty);
    expect(find.text('Sync'), findsNothing);
  });

  testWidgets('it syncs at the start and after a change, not after its own', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    expect(takePaths(), [_pull, _push]);
    await wait(tester, syncDelay);
    expect(takePaths(), isEmpty);

    await addHabit(tester);
    expect(takePaths(), isEmpty);
    await wait(tester, syncDelay);
    expect(takePaths(), [_pull, _push]);
    expect(find.text('Up to date'), findsOneWidget);
  });

  testWidgets('it syncs when the app is back in front, and on a tap', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    await wait(tester, syncDelay);
    takePaths();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await loadDatabase(tester);
    expect(takePaths(), [_pull]);

    await tapAndLoad(tester, find.text('Sync'));
    expect(takePaths(), [_pull]);
  });

  testWidgets('a failure says why, and is tried again', (tester) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    await wait(tester, syncDelay);
    fakeServer.isReachable = false;
    await tapAndLoad(tester, find.text('Sync'));
    expect(find.text('Not synced'), findsOneWidget);
    expect(find.text(AuthFailure.offline.message), findsOneWidget);

    takePaths();
    await fakePhone.setOnline(isOnline: false);
    await loadDatabase(tester);
    expect(takePaths(), isEmpty);
    await fakePhone.setOnline(isOnline: true);
    await loadDatabase(tester);
    expect(takePaths(), [_pull]);

    fakeServer.isReachable = true;
    await wait(tester, syncRetryDelay);
    expect(takePaths(), [_pull]);
    expect(find.text('Up to date'), findsOneWidget);
  });

  testWidgets('a push that fails waits for the next try', (tester) async {
    await pumpAccount(tester, isLoggedIn: true, syncs: true);
    await wait(tester, syncDelay);
    fakeServer.answers[_push] = refusal('INTERNAL_ERROR', 500);
    await addHabit(tester);
    takePaths();
    await wait(tester, syncDelay);
    expect(takePaths(), [_pull, _push]);
    // The pull before it has written to the database, which is no change by the user.
    await wait(tester, syncDelay);
    expect(takePaths(), isEmpty);
    await wait(tester, syncRetryDelay);
    expect(takePaths(), [_pull, _push]);
  });

  testWidgets('an answer nobody can read is a problem of the server', (
    tester,
  ) async {
    await pumpAccount(tester, isLoggedIn: true);
    fakeServer.answers[_pull] = Response('<h1>Hello</h1>', 200);
    await tapAndLoad(tester, find.text('Sync'));
    expect(find.text(AuthFailure.server.message), findsOneWidget);
  });

  testWidgets('a login ended by the server says so and erases nothing', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await addHabit(tester);
    fakeServer.answers[_pull] = refusal('UNAUTHORIZED', 401);
    await tapAndLoad(tester, find.text('Sync'));
    expect(container.read(accountProvider).value, isNull);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text(AuthFailure.loggedOut.message), findsOneWidget);
    expect(await countItems(tester), 1);
  });

  testWidgets('a login does not look synced before its first sync', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    expect(find.text('Up to date'), findsNothing);
    await tapAndLoad(tester, find.text('Sync'));
    expect(find.text('Up to date'), findsOneWidget);

    await container
        .read(accountProvider.notifier)
        .save(testAccount.copyWith(token: 'new.token'));
    await tester.pumpAndSettle();
    expect(find.text('Up to date'), findsNothing);
  });

  testWidgets('a new password during a sync goes on with the new login', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    final answer = Completer<void>();
    fakeServer.delay = answer.future;
    final sync = container.read(syncProvider.notifier).sync();
    await loadDatabase(tester);
    expect(find.text(syncingLabel), findsOneWidget);
    await container
        .read(accountProvider.notifier)
        .save(testAccount.copyWith(token: 'new.token'));
    answer.complete();
    await loadDatabase(tester);
    await sync;
    expect(
      fakeServer.requests.last.headers['authorization'],
      'Bearer new.token',
    );
    expect(fakeServer.sync.rows('categories'), hasLength(14));
  });
}
