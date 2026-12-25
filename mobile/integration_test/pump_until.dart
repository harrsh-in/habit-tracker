import 'package:flutter_test/flutter_test.dart';

// Draws until [isDone], for at most [seconds]. Real answers of the database and the server come outside the frame clock, so pumpAndSettle alone can return too early.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() isDone, {
  int seconds = 10,
}) async {
  for (var tries = 0; tries < seconds * 10 && !isDone(); tries++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
}
