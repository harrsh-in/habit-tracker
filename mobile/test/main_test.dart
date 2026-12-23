import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/main.dart' as app;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('main starts the app with the theme chosen last time', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    expect(await readThemeMode(), ThemeMode.system);
    final lastRun = ProviderContainer();
    await lastRun.read(themeModeProvider.notifier).select(ThemeMode.dark);
    lastRun.dispose();

    await app.main();
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    // `main` makes the container, so it is closed here, with its real database. Pump once so the timer that ends the database streams can run.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(app.HabitTrackerApp)),
    );
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
