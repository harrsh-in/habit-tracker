import 'package:http/http.dart';

// Why the server refused a request, by the code it sends, with the text for the user.
enum AuthFailure implements Exception {
  emailTaken('This email already has an account.', code: 'USER_ALREADY_EXISTS'),
  emailInvalid('Check your email address.', code: 'INVALID_EMAIL'),
  emailNotVerified('Verify your email first.', code: 'EMAIL_NOT_VERIFIED'),
  // No code: the server accepts the request, but gives no login.
  alreadyVerified('Your email is already verified. Go back and log in.'),
  wrongLogin('Wrong email or password.', code: 'INVALID_EMAIL_OR_PASSWORD'),
  wrongPassword('Wrong password.', code: 'INVALID_PASSWORD'),
  weakPassword('Use a stronger password.', code: 'WEAK_PASSWORD'),
  leakedPassword(
    'This password was found in a data leak. Choose another one.',
    code: 'PASSWORD_COMPROMISED',
  ),
  wrongCode(
    'This code is wrong or too old. Check it, or send a new one.',
    code: 'INVALID_OTP',
  ),
  expiredCode('This code is too old. Send a new one.', code: 'OTP_EXPIRED'),
  tooManyCodes(
    'Too many wrong codes. Send a new one.',
    code: 'TOO_MANY_ATTEMPTS',
  ),
  checkFailed(
    'The security check failed. Try again.',
    code: 'VERIFICATION_FAILED',
  ),
  blocked('This account is blocked.', code: 'USER_BLOCKED'),
  proRequired('Nudge Pro is needed to sync.', code: 'PRO_REQUIRED'),
  updateRequired('Update Nudge to go on.', code: 'FORCE_UPDATE_REQUIRED'),
  purchaseNotFound(
    'Google Play does not know this purchase.',
    code: 'PURCHASE_NOT_FOUND',
  ),
  purchaseTaken(
    'This purchase belongs to another account. Log in to that one.',
    code: 'PURCHASE_TAKEN',
  ),
  untrustedApp(
    'This app could not be verified. Install Nudge from Google Play.',
    code: 'INTEGRITY_FAILED',
  ),
  tooManyTries('Too many tries. Wait a minute, then try again.', status: 429),
  loggedOut('You were logged out. Log in and try again.', status: 401),
  offline('Could not reach the server. Check your internet and try again.'),
  server('The server has a problem. Try again later.');

  const AuthFailure(this.message, {this.code, this.status});

  // Looks for the code in the text, as a proxy in front of the server can answer with a page in place of JSON.
  factory AuthFailure.of(Response response) => values.firstWhere(
    (failure) =>
        failure.status == response.statusCode ||
        (failure.code != null && response.body.contains('"${failure.code}"')),
    orElse: () => server,
  );

  final String message;
  final String? code;
  // For an answer without a code of its own. After the codes in the list, as a wrong login is a 401 too.
  final int? status;
}
