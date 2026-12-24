import { z } from 'zod';

// 8 to 128 characters with a small letter, a capital letter, a number and one of ten common symbols (user choice). Other characters are allowed, but do not count as a symbol. The app has the same pattern (mobile/lib/features/account/password_rules.dart), and one of its tests compares the two.
export const passwordPattern =
  /^(?=.{8,128}$)(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%&*_.-])/u;

export const signInPath = '/sign-in/email';

// The paths that take a password. Each schema gives that password.
const passwordSchema = z.string().regex(passwordPattern);
const inPassword = z
  .object({ password: passwordSchema })
  .transform(({ password }) => password);
export const passwordSchemas: Partial<Record<string, z.ZodType<string>>> = {
  '/sign-up/email': inPassword,
  [signInPath]: inPassword,
  '/email-otp/reset-password': inPassword,
  '/change-password': z
    .object({ newPassword: passwordSchema })
    .transform(({ newPassword }) => newPassword),
};
