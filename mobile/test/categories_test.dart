import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';

void main() {
  test('every category has its own color, never a status or accent color', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      final used = [
        for (final category in categories)
          categoryStyle(colors, category).color,
        colors.highlight,
        colors.done,
        colors.failed,
        colors.pending,
        colors.skipped,
        colors.edit,
      ];
      expect(used.toSet().length, used.length);
      expect(categoryStyle(colors, categories.last).color, colors.muted);
    }
  });
}
