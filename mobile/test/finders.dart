import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/features/account/account_field.dart';

// Shared by the widget tests and the tests on a phone, so it holds no fake.

// [finder] inside a widget of the type [parent].
Finder inside(Type parent, Finder finder) =>
    find.descendant(of: find.byType(parent), matching: finder);

// The text field of an account page or dialog, by its label.
Finder field(String label) => find.descendant(
  of: find.widgetWithText(AccountField, label),
  matching: find.byType(TextField),
);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
