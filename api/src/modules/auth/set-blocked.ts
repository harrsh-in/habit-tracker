import type { Auth } from './auth';

import { findUserId } from './find-user-id';

// Blocks or unblocks the account of [email] and gives its id, or nothing when there is none. The logins stay, so the server still knows the phones of a blocked user.
export async function setBlocked(
  auth: Auth,
  email: string,
  isBlocked: boolean,
): Promise<string | undefined> {
  const userId = await findUserId(auth, email);
  if (userId === undefined) return undefined;

  // Also renews the sessions that Redis holds, so it counts from the next request on.
  const { internalAdapter } = await auth.$context;
  await internalAdapter.updateUser(userId, {
    blockedAt: isBlocked ? new Date() : null,
  });
  return userId;
}
