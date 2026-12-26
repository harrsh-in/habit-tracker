import type { Auth } from './auth';

// As the delete-user path of Better Auth does, so the sessions in Redis go too.
export async function eraseAccount(auth: Auth, userId: string): Promise<void> {
  const { internalAdapter } = await auth.$context;
  await internalAdapter.deleteUser(userId);
  await internalAdapter.deleteUserSessions(userId);
}
