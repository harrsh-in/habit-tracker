import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';

import 'contrast.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('every ${brightness.name} color can be read where it is used', () {
      final colors = AppColors.of(brightness);
      final AppColors(:background, :surface, :elevated, :cell) = colors;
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
        (colors.highlight, colors.highlightSoft),
        (colors.done, colors.doneSoft),
        (colors.failed, colors.failedSoft),
        (colors.pending, colors.pendingSoft),
        (colors.skipped, colors.skippedSoft),
        (colors.edit, colors.editSoft),
      ];
      // Text: 4.5:1.
      expectRatio(4.5, [colors.text, colors.muted], [colors.hairline]);
      expectRatio(4.5, [colors.text, colors.muted, colors.faint], [cell]);
      expectRatio(4.5, [colors.muted], [colors.highlightSoft]);
      expectRatio(
        4.5,
        [
          colors.text,
          colors.muted,
          colors.faint,
          colors.orange,
          colors.yellow,
          for (final (color, _) in soft) color,
        ],
        [background, surface, elevated],
      );
      expectRatio(4.5, [colors.onHighlight], [colors.highlight]);
      for (final (color, fill) in soft) {
        expectRatio(
          4.5,
          [color],
          [
            for (final base in [background, surface])
              Color.alphaBlend(fill, base),
          ],
        );
      }
      for (final color in [
        colors.done,
        colors.failed,
        colors.pending,
        colors.orange,
        colors.yellow,
      ]) {
        expectRatio(
          4.5,
          [color],
          [Color.alphaBlend(colors.soft(color), background)],
        );
      }
      // Outlines: 3:1.
      expectRatio(3, [colors.border], [background, surface, elevated]);
    });
  }
}
