import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/features/account/password_level.dart';
import 'package:nudge/features/account/password_rules.dart';

void main() {
  test('the app and the API have the same password pattern', () {
    expect(
      File('../api/src/modules/auth/password.ts').readAsStringSync(),
      contains('/${passwordPattern.pattern}/u;'),
    );
  });

  test('every symbol on the screen counts, and no other character', () {
    for (final symbol in passwordSymbols.split('')) {
      expect(passwordPattern.hasMatch('Abcdef1$symbol'), isTrue);
    }
    for (final other in ['~', '€', ' ', 'x', '2']) {
      expect(passwordPattern.hasMatch('Abcdef1$other'), isFalse);
    }
  });

  for (final (password, level) in [
    ('', PasswordLevel.empty),
    ('abc', PasswordLevel.weak),
    ('abcdefgh', PasswordLevel.weak),
    ('abcdefg1', PasswordLevel.fair),
    ('Abcdefg1', PasswordLevel.medium),
    ('Abcdef1!', PasswordLevel.strong),
    ('Abcdefghijklm1!', PasswordLevel.veryStrong),
  ]) {
    test('"$password" is ${level.name}', () {
      expect(PasswordLevel.of(password), level);
    });
  }
}
