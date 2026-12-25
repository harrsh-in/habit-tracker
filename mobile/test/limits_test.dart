import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/limits.dart';

void main() {
  test('the app and the API have the same limits', () {
    final limits = {
      for (final match in RegExp(
        r'export const (\w+) = ([\d_]+);',
      ).allMatches(File('../api/src/contracts/limits.ts').readAsStringSync()))
        match[1]: num.parse('${match[2]}'.replaceAll('_', '')),
    };
    expect(limits, {
      'titleMaxLength': titleMaxLength,
      'noteMaxLength': noteMaxLength,
      'categoryNameMaxLength': categoryNameMaxLength,
      'unitMaxLength': unitMaxLength,
      'nameMaxLength': nameMaxLength,
      'maxAmount': maxAmount,
    });
  });

  test('the app sends no more rows than the API takes', () {
    expect(
      File('../api/src/contracts/sync.ts').readAsStringSync(),
      contains('export const maxRows = $maxPushRows;'),
    );
  });
}
