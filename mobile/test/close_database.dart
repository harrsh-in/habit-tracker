import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';

// Drift closes with real async, which fake async in widget tests blocks. Remove the tree and pump once first so the timer that ends its streams can run.
Future<void> closeDatabase(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(database.close);
}
