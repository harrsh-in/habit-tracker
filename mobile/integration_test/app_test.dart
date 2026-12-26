import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/save_or_tell.dart';

import '../test/fake_phone.dart' show lifetimePro;
import '../test/finders.dart';
import 'pump_until.dart';
import 'start_app.dart';

// Runs the real app on a connected phone: the encrypted database, the Keystore key and the router, none of them faked. It cannot run on the computer itself, as there is no Keystore there.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new habit shows on Today and can be marked done', (
    tester,
  ) async {
    // The database stays on the device between runs, so each run adds its own habit.
    final title = 'Read ${DateTime.now().millisecondsSinceEpoch}';
    // With Pro, or a run after the fifth would add a locked habit.
    await saveEntitlement(Entitlement.fromJson(lifetimePro));
    addTearDown(() => saveEntitlement(null));
    await startApp(tester);

    await tapAndSettle(tester, find.byType(FloatingActionButton));
    // Rows from earlier runs show a Habit chip too; the sheet is on top.
    await tapAndSettle(tester, find.text('Habit').last);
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
    await tapAndSettle(tester, find.text(title));
    await tester.tap(find.text('Done').last);
    // The open sheet shows a check of its own, so wait for it to close too.
    await pumpUntil(
      tester,
      () =>
          find.text('Skip').evaluate().isEmpty &&
          find.byIcon(Icons.check).evaluate().length > doneBefore,
    );
    expect(find.byIcon(Icons.check), findsNWidgets(doneBefore + 1));
  });
}
