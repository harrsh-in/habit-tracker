import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/features/today/status_disc.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('disc shows a clock, a check or a cross, with its label', (
    tester,
  ) async {
    const colors = AppColors.dark;
    for (final (status, icon, color) in [
      (ItemStatus.pending, Icons.schedule, colors.muted),
      (ItemStatus.upcoming, Icons.schedule, colors.faint),
      (ItemStatus.inProgress, Icons.more_horiz, colors.muted),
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
