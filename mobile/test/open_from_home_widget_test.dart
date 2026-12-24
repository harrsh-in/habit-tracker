import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/home_widget/open_from_home_widget.dart';
import 'package:nudge/core/notifications/notification_sync_provider.dart';

import 'fake_phone.dart';
import 'pump_today.dart';

// The sync of the widget reads the database several times in a row, and each read needs its own wait.
Future<void> _loadAll(WidgetTester tester) async {
  for (var reads = 0; reads < 6; reads++) {
    await loadDatabase(tester);
  }
}

void main() {
  testWidgets('a tap on a numeric item of the widget asks for its number', (
    tester,
  ) async {
    fakePhone.hasWidget = true;
    final container = await pumpToday(tester, routed: true);
    container.listen(notificationSyncProvider, (_, _) {});
    await addItem(tester, target: 5);
    final item = (await tester.runAsync(
      testDatabase.select(testDatabase.actions).getSingle,
    ))!;
    final address = 'nudge://log?id=${item.actionId}';
    Future<void> tap(String address) {
      fakePhone.widgetTaps.success(address);
      return _loadAll(tester);
    }

    fakePhone.widgetLaunch = address;
    openFromHomeWidget(container);
    await _loadAll(tester);
    expect(find.text('Target: 5 km'), findsOneWidget);

    // A second tap puts a new dialog in place of the open one.
    await tester.enterText(find.byType(TextField), '99');
    await tap(address);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('99'), findsNothing);

    await tester.enterText(find.byType(TextField), '5');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await _loadAll(tester);
    expect(find.byType(Dialog), findsNothing);
    expect(
      fakePhone.argumentsOf('saveWidgetData').last.toString(),
      allOf(contains('5 of 5 km'), contains('"status":"done"')),
    );

    for (final other in ['nudge://log?id=unknown', 'nudge://log', '']) {
      await tap(other);
      expect(find.byType(Dialog), findsNothing, reason: other);
    }
  });
}
