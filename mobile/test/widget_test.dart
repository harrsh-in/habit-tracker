import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/main.dart';

import 'close_database.dart';

void main() {
  testWidgets('App builds', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const NudgeApp(),
      ),
    );

    expect(find.byType(NudgeApp), findsOneWidget);
    await closeDatabase(tester, database);
  });
}
