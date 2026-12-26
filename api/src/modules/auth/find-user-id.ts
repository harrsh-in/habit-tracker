import type { Auth } from './auth';

export async function findUserId(
  auth: Auth,
  email: string,
): Promise<string | undefined> {
  const { internalAdapter } = await auth.$context;
  const found = await internalAdapter.findUserByEmail(email);
  return found?.user.id;
}
