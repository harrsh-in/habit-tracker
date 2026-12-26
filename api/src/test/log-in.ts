import type { Database } from '../db';
import type { Email } from '../lib/email';
import type { Auth } from '../modules/auth/auth';

import { users } from '../db/schemas';
import { readCode } from './read-code';

// Signs up a new user each time, with a session in the memory of Better Auth and a row in [database]. A test sets the columns it is about.
export function createLogIn(auth: Auth, database: Database, emails: Email[]) {
  let userCount = 0;
  return async (columns: Partial<typeof users.$inferInsert> = {}) => {
    userCount += 1;
    const email = `user-${userCount}@example.com`;
    await auth.api.signUpEmail({
      body: { name: 'Asha', email, password: 'First-password-1' },
    });
    const { headers, response } = await auth.api.verifyEmailOTP({
      body: { email, otp: readCode(emails) },
      returnHeaders: true,
    });
    const userId = response.user.id;
    await database
      .insert(users)
      .values({ id: userId, name: 'Asha', email, ...columns });
    return { userId, email, token: String(headers.get('set-auth-token')) };
  };
}
