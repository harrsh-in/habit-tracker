import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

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
}
