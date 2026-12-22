import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/main.dart' as app;

void main() {
  testWidgets('main starts the app', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    app.main();
    await tester.pump();

    expect(find.byType(app.HabitTrackerApp), findsOneWidget);

    // Removing the app closes its real database. Pump once so the timer that
    // ends the database streams can run.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
