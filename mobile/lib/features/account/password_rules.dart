// The symbols that count. Only common ones, so the list is easy to read (user choice). Others are allowed, but do not count.
const passwordSymbols = r'!@#$%&*-_.';

// What a password needs (user choice), with the text for the user. Together they are one pattern, the same as in the API (api/src/modules/auth/password.ts). A test compares the two.
final passwordRules = [
  (label: '8 to 128 characters', pattern: r'(?=.{8,128}$)'),
  (label: 'A small letter (a-z)', pattern: '(?=.*[a-z])'),
  (label: 'A capital letter (A-Z)', pattern: '(?=.*[A-Z])'),
  (label: 'A number (0-9)', pattern: r'(?=.*\d)'),
  (
    label: 'A symbol: ${passwordSymbols.split('').join(' ')}',
    pattern: r'(?=.*[!@#$%&*_.-])',
  ),
];

final passwordPattern = passwordRegExp(
  passwordRules.map((rule) => rule.pattern).join(),
);

RegExp passwordRegExp(String rules) => RegExp('^$rules', unicode: true);
