import { isPasswordCompromised } from 'better-auth/plugins';

// Three tries of 3 seconds with a short pause between them end within 10 seconds (user choice). The app waits 20 seconds for an answer.
const maxTries = 3;
const tryTimeoutMs = 3_000;
const pauseMs = 500;

const wait = async (durationMs: number) =>
  new Promise<void>((resolve) => {
    setTimeout(resolve, durationMs);
  });

// Asks Have I Been Pwned, which gets only the first 5 characters of the SHA-1 hash. Undefined when it does not answer.
export async function isPasswordLeaked(
  password: string,
  triesLeft = maxTries,
): Promise<boolean | undefined> {
  const isLeaked = await Promise.race([
    isPasswordCompromised(password).catch(() => undefined),
    wait(tryTimeoutMs),
  ]);
  if (typeof isLeaked === 'boolean') return isLeaked;
  if (triesLeft === 1) return undefined;

  await wait(pauseMs);
  return isPasswordLeaked(password, triesLeft - 1);
}
