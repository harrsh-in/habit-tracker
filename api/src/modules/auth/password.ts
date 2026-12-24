// 8 to 128 characters with a small letter, a capital letter, a number and one of ten common symbols (user choice). Other characters are allowed, but do not count as a symbol. The app has the same pattern (mobile/lib/features/account/password_rules.dart), and one of its tests compares the two.
export const passwordPattern =
  /^(?=.{8,128}$)(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%&*_.-])/u;

// The paths that take a password, and its name in the body.
export const passwordKeys: Partial<Record<string, string>> = {
  '/sign-up/email': 'password',
  '/sign-in/email': 'password',
  '/email-otp/reset-password': 'password',
  '/change-password': 'newPassword',
};
