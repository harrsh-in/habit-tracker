import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/field_row.dart';

import 'pump_today.dart' show useLargeText;

void main() {
  testWidgets('a near miss on the cross clears instead of opening', (
    tester,
  ) async {
    for (final inset in [sidePadding, 0.0]) {
      final taps = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldRow(
              label: 'Time',
              value: '9:00 AM',
              inset: inset,
              onTap: () => taps.add('open'),
              onClear: () => taps.add('clear'),
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(FieldRow));
      // The cross lines up with the content of the other rows.
      expect(tester.getRect(find.byIcon(Icons.close)).right, row.right - inset);

      for (final distance in [1, tapTargetSize - 1, tapTargetSize + 1]) {
        await tester.tapAt(Offset(row.right - distance, row.top + space4));
      }
      expect(taps, ['clear', 'clear', 'open'], reason: 'inset $inset');
    }
  });

  testWidgets('a value goes under its label only when it does not fit', (
    tester,
  ) async {
    var isCleared = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FieldRow(
            label: 'Daily Overview',
            value: '9:00',
            onClear: () => isCleared = true,
          ),
        ),
      ),
    );
    Offset place(String text) => tester.getTopLeft(find.text(text));
    double height() => tester.getSize(find.byType(FieldRow)).height;
    expect(place('9:00').dy, place('Daily Overview').dy);
    expect(height(), rowHeight);

    useLargeText(tester);
    await tester.pumpAndSettle();
    expect(place('9:00').dx, place('Daily Overview').dx);
    expect(place('9:00').dy, greaterThan(place('Daily Overview').dy));
    expect(height(), greaterThan(rowHeight));
    await tester.tap(find.byIcon(Icons.close));
    expect(isCleared, isTrue);
  });
}
