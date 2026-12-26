import type { Auth } from './auth';

// Blocks or unblocks the account of [email]. False when there is none. The logins stay, so the server still knows the phones of a blocked user.
export async function setBlocked(
  auth: Auth,
  email: string,
  isBlocked: boolean,
): Promise<boolean> {
  const { internalAdapter } = await auth.$context;
  const found = await internalAdapter.findUserByEmail(email);
  if (!found) return false;

  // Also renews the sessions that Redis holds, so it counts from the next request on.
  await internalAdapter.updateUser(found.user.id, {
    blockedAt: isBlocked ? new Date() : null,
  });
  return true;
}
