import { APIError } from 'better-auth/api';

interface BlockableUser {
  id: string;
  blockedAt?: Date | null;
}

// The app erases the data of this account from the phone when it reads this answer (user choice), so the id is in it.
export function refuseBlocked(user: BlockableUser | null | undefined): void {
  if (!user || (user.blockedAt ?? null) === null) return;

  throw new APIError('FORBIDDEN', {
    code: 'USER_BLOCKED',
    message: 'This account is blocked',
    userId: user.id,
  });
}

// Refuses the request of a blocked user by the token of a login, signed or not. This has to run before Better Auth reads the session, as it deletes an expired one.
export async function refuseBlockedLogin(
  credentials: (string | null | undefined)[],
  findSession: (token: string) => Promise<{ user: BlockableUser } | null>,
): Promise<void> {
  const tokens = credentials
    .map((credential) => credential?.trim().split('.')[0] ?? '')
    .filter((token) => token !== '');
  for (const session of await Promise.all(tokens.map(findSession))) {
    refuseBlocked(session?.user);
  }
}
