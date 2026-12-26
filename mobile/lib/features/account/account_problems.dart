import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/features/account/password_rules.dart';

final _email = RegExp(r'^\S+@\S+\.\S+$');

// Shown in a dialog while the server answers.
const sendingLabel = 'Sending ...';

// What is wrong with a value, or null. The server has the last word.
String? nameProblem(String name) => name.isEmpty ? 'Enter your name.' : null;

String? emailProblem(String email) => _email.hasMatch(email)
    ? null
    : email.isEmpty
    ? 'Enter your email.'
    : AuthFailure.emailInvalid.message;

String? newEmailProblem(String email, {required String current}) =>
    emailProblem(email) ??
    (email == current ? 'This is your email already.' : null);

String? repeatProblem(String password, {required String first}) =>
    password == first ? null : 'The new passwords do not match.';

String? codeProblem(String code) =>
    code.length == codeLength ? null : 'Enter the $codeLength digits.';

String? passwordProblem(String password) => passwordPattern.hasMatch(password)
    ? null
    : password.isEmpty
    ? 'Enter your password.'
    : 'Check your password. It has 8 or more characters, with a small letter, a capital letter, a number and a symbol.';
