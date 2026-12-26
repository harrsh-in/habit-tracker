import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/pro/store.dart';

import 'fake_phone.dart';

// A new, empty database. The caller closes it.
AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

// The same for a widget test, closed after it.
AppDatabase widgetDatabase(WidgetTester tester) {
  final database = memoryDatabase();
  addTearDown(() => closeDatabase(tester, database));
  return database;
}

// A container that reads [database], disposed after the test.
ProviderContainer databaseContainer(
  AppDatabase database, [
  List<Override> overrides = const [],
]) {
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      // No Google Play on the computer.
      inAppPurchaseProvider.overrideWithValue(fakePhone.store),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

// Drift closes with real async, which fake async in widget tests blocks. Remove the tree and pump once first so the timer that ends its streams can run.
Future<void> closeDatabase(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(database.close);
}
