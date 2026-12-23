import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/main.dart' as app;

void main() {
  testWidgets('main starts the app', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    app.main();
    await tester.pump();

    expect(find.byType(app.HabitTrackerApp), findsOneWidget);

    // `main` makes the container, so it is closed here, with its real database. Pump once so the timer that ends the database streams can run.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(app.HabitTrackerApp)),
    );
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
