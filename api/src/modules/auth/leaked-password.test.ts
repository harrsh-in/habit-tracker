import { afterEach, beforeEach, expect, it, vi } from 'vitest';

import { isPasswordLeaked } from './leaked-password';

// The question Better Auth sends to Have I Been Pwned. It throws when there is no good answer.
const askOnce = vi.hoisted(() => vi.fn<() => Promise<boolean>>());
vi.mock('better-auth/plugins', () => ({ isPasswordCompromised: askOnce }));

beforeEach(() => {
  vi.useFakeTimers();
});
afterEach(() => {
  vi.useRealTimers();
  askOnce.mockReset();
});

it.each([true, false])('takes the first answer: %s', async (isLeaked) => {
  askOnce.mockResolvedValue(isLeaked);
  expect(await isPasswordLeaked('password')).toBe(isLeaked);
  expect(askOnce).toHaveBeenCalledOnce();
});

it('tries again after an error', async () => {
  askOnce
    .mockRejectedValueOnce(new Error('No connection'))
    .mockRejectedValueOnce(new Error('Status: 503'))
    .mockResolvedValueOnce(true);
  const pending = isPasswordLeaked('password');
  await vi.runAllTimersAsync();
  expect(await pending).toBe(true);
});

it('gives up after 3 tries and within 10 seconds', async () => {
  askOnce.mockReturnValue(Promise.race([]));
  const pending = isPasswordLeaked('password');
  await vi.advanceTimersByTimeAsync(10_000);
  // Settled by now, as no timer moves any more.
  expect(await pending).toBeUndefined();
  expect(askOnce).toHaveBeenCalledTimes(3);
});
