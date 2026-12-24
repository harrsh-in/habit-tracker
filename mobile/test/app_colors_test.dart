import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';

import 'contrast.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('every ${brightness.name} color can be read where it is used', () {
      final colors = AppColors.of(brightness);
      final AppColors(:background, :surface, :subtle, :highlightSoft) = colors;
      void expectRatio(double ratio, List<Color> inks, List<Color> fills) {
        for (final ink in inks) {
          for (final fill in fills) {
            expect(
              contrast(ink, fill),
              greaterThanOrEqualTo(ratio),
              reason: '$ink on $fill',
            );
          }
        }
      }

      final soft = [
        (colors.done, colors.doneSoft),
        (colors.failed, colors.failedSoft),
        (colors.pending, colors.pendingSoft),
        (colors.skipped, colors.skippedSoft),
        (colors.orange, colors.orangeSoft),
      ];
      // Text: 4.5:1.
      expectRatio(
        4.5,
        [colors.text, colors.muted, colors.faint],
        [background, surface, subtle],
      );
      expectRatio(4.5, [colors.text, colors.muted], [highlightSoft]);
      expectRatio(4.5, [colors.onHighlight], [colors.highlight]);
      // The Stop button of an alarm has very large text.
      expectRatio(3, [colors.onHighlight], [colors.failedSolid]);
      for (final (color, fill) in soft) {
        expectRatio(4.5, [color], [background, surface, fill]);
        expectRatio(4.5, [colors.text], [fill]);
      }
      // Outlines and shapes: 3:1.
      expectRatio(
        3,
        [
          colors.highlight,
          colors.border,
          colors.doneSolid,
          colors.failedSolid,
          colors.pendingSolid,
          colors.skippedSolid,
        ],
        [background, surface],
      );
      expectRatio(3, [colors.highlight], [highlightSoft]);
    });
  }
}
