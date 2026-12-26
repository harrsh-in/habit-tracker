import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/main.dart';

import 'test_database.dart';

void main() {
  testWidgets('App builds', (tester) async {
    final database = memoryDatabase();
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
