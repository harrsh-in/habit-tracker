import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/field_row.dart';

import 'pump_account.dart';
import 'pump_today.dart' show sidewaysPhone, useLargeText;

// The texts of the rows on screen that end in dots.
Iterable<String> cutTexts(WidgetTester tester) => tester
    .renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(FieldRow),
        matching: find.byType(RichText),
      ),
    )
    .where((paragraph) => paragraph.didExceedMaxLines)
    .map((paragraph) => paragraph.text.toPlainText());

void main() {
  for (final size in [const Size(360, 640), sidewaysPhone]) {
    for (final isLoggedIn in [false, true]) {
      testWidgets(
        'every row fits large text on $size, logged in: $isLoggedIn',
        (tester) async {
          await pumpAccount(tester, isLoggedIn: isLoggedIn);
          useLargeText(tester, size: size);
          await tester.pumpAndSettle();
          final page = tester
              .state<ScrollableState>(find.byType(Scrollable).last)
              .position;
          final cut = {...cutTexts(tester)};
          while (page.extentAfter > 0) {
            page.jumpTo(page.pixels + page.extentAfter.clamp(0, 100));
            await tester.pumpAndSettle();
            cut.addAll(cutTexts(tester));
          }
          expect(find.text('Version'), findsOneWidget);
          expect(cut, isEmpty);
        },
      );
    }
  }
}
