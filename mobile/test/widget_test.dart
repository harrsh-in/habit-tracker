import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/main.dart';

import 'close_database.dart';

void main() {
  testWidgets('App builds', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const HabitTrackerApp(),
      ),
    );

    expect(find.byType(HabitTrackerApp), findsOneWidget);
    await closeDatabase(tester, database);
  });
}
