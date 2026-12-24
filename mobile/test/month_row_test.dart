import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/month_row.dart';

void main() {
  testWidgets('the day is in the middle after a first frame with no size', (
    tester,
  ) async {
    Future<void> pumpRow(double width) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: width,
            child: MonthRow(
              month: DateTime(2026, 12),
              focusDay: DateTime(2026, 12, 24),
              extent: 50,
              anchor: 0.5,
              dayBuilder: (day) => Text('${day.day}'),
            ),
          ),
        ),
      ),
    );

    await pumpRow(0);
    await pumpRow(300);
    final row = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(row.position.pixels, 23.5 * 50 - 150);
  });
}
