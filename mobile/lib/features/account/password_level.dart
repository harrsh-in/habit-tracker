import 'package:nudge/features/account/password_rules.dart';

// The length NIST asks for when the password is the only proof (SP 800-63B-4).
const _longLength = 15;

// How strong a password is. The index is the number of filled parts of the bar.
enum PasswordLevel {
  empty('Empty'),
  weak('Weak'),
  fair('Fair'),
  medium('Medium'),
  strong('Strong. With $_longLength or more characters it is very strong.'),
  veryStrong('Very strong');

  const PasswordLevel(this.label);

  // A password that breaks a rule is medium at most. After that only the length counts, as it helps more than another symbol.
  factory PasswordLevel.of(String password) {
    if (password.isEmpty) return empty;
    final missing = passwordRules
        .where((rule) => !passwordRegExp(rule.pattern).hasMatch(password))
        .length;
    return switch (missing) {
      0 => password.length < _longLength ? strong : veryStrong,
      1 => medium,
      2 => fair,
      _ => weak,
    };
  }

  final String label;
}
