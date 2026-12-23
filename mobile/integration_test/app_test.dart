import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

// Runs the real app on a phone or emulator: the encrypted database, the Keystore key and the router, none of them faked. It cannot run on the computer itself, as there is no Keystore there.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Real database writes finish outside the frame clock, so pumpAndSettle alone can return too early.
  Future<void> pumpUntil(WidgetTester tester, bool Function() isDone) async {
    for (var tries = 0; tries < 100 && !isDone(); tries++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
  }

  testWidgets('a new habit shows on Today and can be marked done', (
    tester,
  ) async {
    // The database stays on the device between runs, so each run adds its own habit.
    final title = 'Read ${DateTime.now().millisecondsSinceEpoch}';
    // Answered before, so the question about usage data does not cover the app.
    final settings = ProviderContainer();
    await settings.read(consentProvider.notifier).setConsent(isGranted: false);
    settings.dispose();
    await app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    // Rows from earlier runs show a Habit chip too; the sheet is on top.
    await tester.tap(find.text('Habit').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, title);
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Save'));
    await pumpUntil(tester, () => find.text('New habit').evaluate().isEmpty);
    expect(find.text(saveFailedMessage), findsNothing);
    expect(find.text('New habit'), findsNothing);
    expect(find.text(title), findsOneWidget);

    final doneBefore = find.byIcon(Icons.check).evaluate().length;
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done').last);
    // The open sheet shows a check of its own, so wait for it to close too.
    await pumpUntil(
      tester,
      () =>
          find.text('Reset entry').evaluate().isEmpty &&
          find.byIcon(Icons.check).evaluate().length > doneBefore,
    );
    expect(find.byIcon(Icons.check), findsNWidgets(doneBefore + 1));
  });
}
