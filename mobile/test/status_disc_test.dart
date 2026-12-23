import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/features/today/status_disc.dart';

void main() {
  testWidgets('disc shows a clock, a check or a cross, with its label', (
    tester,
  ) async {
    const colors = AppColors.dark;
    for (final (status, icon, color) in [
      (ItemStatus.pending, Icons.schedule, colors.muted),
      (ItemStatus.upcoming, Icons.schedule, colors.faint),
      (ItemStatus.done, Icons.check, colors.done),
      (ItemStatus.failed, Icons.close, colors.failed),
      (ItemStatus.skipped, Icons.remove, colors.skipped),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: StatusDisc(status),
        ),
      );
      expect(tester.widget<Icon>(find.byIcon(icon)).color, color);
      expect(find.bySemanticsLabel(status.label), findsOneWidget);
    }
  });
}
