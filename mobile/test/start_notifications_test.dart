import 'dart:async';
import 'dart:ui' show IsolateNameServer;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/notifications/overview_time.dart';
import 'package:nudge/core/notifications/start_notifications.dart';
import 'package:nudge/core/write_in_background.dart';
import 'package:nudge/main.dart';

import 'close_database.dart';
import 'fake_phone.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart' show loadDatabase;

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(() => closeDatabase(tester, database));
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    // Off, so only what a test does is planned.
    await container.read(overviewTimeProvider.notifier).choose(null);
    await tester.runAsync(
      () => database.into(database.actions).insert(habitItem()),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NudgeApp()),
    );
    unawaited(startNotifications(container));
    await loadDatabase(tester);
  }

  testWidgets('it makes a page in the Android settings per channel', (
    tester,
  ) async {
    await start(tester);

    expect(
      [
        for (final channel in fakePhone.argumentsOf(
          'createNotificationChannel',
        ))
          (channel! as Map<Object?, Object?>)['name'],
      ],
      ['Notification Reminders', 'Alarm Reminders', 'Daily Overview'],
    );
  });

  testWidgets('it asks for the permission on the first open only', (
    tester,
  ) async {
    await start(tester);
    expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);

    await startNotifications(container);
    expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);
  });

  testWidgets('quick changes share one waiting sync', (tester) async {
    await start(tester);
    fakePhone.calls.clear();
    for (var changes = 0; changes < 5; changes++) {
      database.markTablesUpdated(database.allTables);
    }
    await loadDatabase(tester);
    // The one that runs and the one that waits for it.
    expect(
      fakePhone.argumentsOf('pendingNotificationRequests').length,
      inInclusiveRange(1, 2),
    );
  });

  testWidgets('the overview time and a change from outside plan again', (
    tester,
  ) async {
    await start(tester);
    expect(fakePhone.planned, isEmpty);

    await container
        .read(overviewTimeProvider.notifier)
        .choose(const TimeOfDay(hour: 7, minute: 0));
    await loadDatabase(tester);
    expect(fakePhone.planned.length, inInclusiveRange(plannedDays - 1, 30));

    fakePhone.calls.clear();
    IsolateNameServer.lookupPortByName(databaseChangedPort)?.send(null);
    await loadDatabase(tester);
    expect(fakePhone.argumentsOf('pendingNotificationRequests'), isNotEmpty);
  });
}
