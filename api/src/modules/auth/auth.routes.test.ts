import type { Email } from '../../lib/email';
import type { Auth } from './auth';
import type { FastifyInstance } from 'fastify';

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { buildTestApp } from '../../test/build-test-app';
import { countLimited } from '../../test/count-limited';
import { readCode } from '../../test/read-code';
import { setBlocked } from './set-blocked';

const email = 'asha@example.com';
const password = 'First-password-1';
const newPassword = 'Second-password-2';
const newUser = { name: 'Asha', email, password };
const passedCheck = { 'x-captcha-response': 'passed' };
// What a client can claim as its address, one for each try.
const claimedAddresses = ['1.1.1.1', '2.2.2.2', '3.3.3.3', '4.4.4.4'];

const leakedPassword = 'Leaked-password-3';
// What isPasswordLeaked says about any other password. Undefined means that the service is down.
let isOtherLeaked: boolean | undefined;

vi.mock('./leaked-password', () => ({
  isPasswordLeaked: async (candidate: string) =>
    Promise.resolve(candidate === leakedPassword ? true : isOtherLeaked),
}));

// Stands in for Cloudflare, which only accepts the token above.
vi.stubGlobal('fetch', async (_url: string, { body }: { body: string }) => {
  const isPassed = body.includes(passedCheck['x-captcha-response']);
  return Promise.resolve(
    new Response(`{"success":${isPassed}}`, {
      headers: { 'content-type': 'application/json' },
    }),
  );
});

describe('auth routes', () => {
  let app: FastifyInstance;
  let auth: Auth;
  let emails: Email[];
  let authTables: Record<string, unknown[]>;

  beforeEach(() => {
    isOtherLeaked = false;
    ({ app, auth, emails, authTables } = buildTestApp());
  });
  afterEach(async () => app.close());

  const post = async (
    path: string,
    payload: object,
    token?: string,
    extraHeaders?: Record<string, string>,
  ) =>
    app.inject({
      method: 'POST',
      url: `/api/auth${path}`,
      payload,
      headers: {
        ...passedCheck,
        ...extraHeaders,
        ...(token !== undefined && { authorization: `Bearer ${token}` }),
      },
    });
  const getSession = async (token: string) => {
    const response = await app.inject({
      url: '/api/auth/get-session',
      headers: { authorization: `Bearer ${token}` },
    });
    return response.json<{ user: { email: string } } | null>();
  };
  const signInWith = async (
    headers: Record<string, string>,
    remoteAddress?: string,
  ) =>
    app.inject({
      method: 'POST',
      url: '/api/auth/sign-in/email',
      payload: { email, password },
      headers: { ...passedCheck, ...headers },
      ...(remoteAddress !== undefined && { remoteAddress }),
    });
  const signIn = async (chosenPassword: string) =>
    post('/sign-in/email', { email, password: chosenPassword });

  // Returns the signed token the app sends with each later request.
  const signUp = async () => {
    await post('/sign-up/email', newUser);
    const response = await post('/email-otp/verify-email', {
      email,
      otp: readCode(emails),
    });
    return String(response.headers['set-auth-token']);
  };

  it('signs in only after the email is verified', async () => {
    const signedUp = await post('/sign-up/email', newUser);
    expect(signedUp.json()).toMatchObject({ token: null });
    expect((await signIn(password)).statusCode).toBe(403);

    const verified = await post('/email-otp/verify-email', {
      email,
      otp: readCode(emails),
    });
    const token = String(verified.headers['set-auth-token']);

    expect(verified.headers['cache-control']).toBe('no-store');
    expect(await getSession(token)).toMatchObject({ user: { email } });
    expect((await signIn(password)).statusCode).toBe(200);
  });

  it('ends the session on sign-out', async () => {
    const token = await signUp();
    expect((await post('/sign-out', {}, token)).statusCode).toBe(200);
    expect(await getSession(token)).toBeNull();
  });

  it('resets a forgotten password and ends the old sessions', async () => {
    const token = await signUp();
    await post('/email-otp/request-password-reset', { email });
    const reset = await post('/email-otp/reset-password', {
      email,
      otp: readCode(emails),
      password: newPassword,
    });

    expect(reset.statusCode).toBe(200);
    expect(await getSession(token)).toBeNull();
    expect((await signIn(password)).statusCode).toBe(401);
    expect((await signIn(newPassword)).statusCode).toBe(200);
  });

  describe('blocked user', () => {
    const anyUserId: unknown = expect.any(String);
    const userBlocked = { code: 'USER_BLOCKED', userId: anyUserId };
    const askSession = async (headers: Record<string, string>) =>
      app.inject({ url: '/api/auth/get-session', headers });
    const blockedSignUp = async () => {
      const token = await signUp();
      expect(await setBlocked(auth, email, true)).toEqual(anyUserId);
      return token;
    };

    it('is refused with the token or the cookie of an old login', async () => {
      const token = await blockedSignUp();
      for (const response of await Promise.all([
        askSession({ authorization: `Bearer ${token}` }),
        askSession({ cookie: `better-auth.session_token=${token}` }),
      ])) {
        expect(response.statusCode).toBe(403);
        expect(response.json()).toMatchObject(userBlocked);
      }
    });

    it('is still told after the login has expired', async () => {
      const token = await signUp();
      await setBlocked(auth, email, true);
      vi.useFakeTimers({ now: Date.now() + 31 * 86_400_000 });
      const response = await askSession({ authorization: `Bearer ${token}` });
      vi.useRealTimers();

      expect(response.json()).toMatchObject(userBlocked);
    });

    it('cannot log in or set a new password, and keeps the old login', async () => {
      const token = await blockedSignUp();
      await post('/email-otp/request-password-reset', { email });
      const reset = await post('/email-otp/reset-password', {
        email,
        otp: readCode(emails),
        password: newPassword,
      });

      expect((await signIn(password)).json()).toMatchObject(userBlocked);
      expect(reset.json()).toMatchObject(userBlocked);
      expect(
        (await askSession({ authorization: `Bearer ${token}` })).json(),
      ).toMatchObject(userBlocked);
    });

    it('goes on with the same login after an unblock', async () => {
      const token = await blockedSignUp();
      await setBlocked(auth, email, false);

      expect(await getSession(token)).toMatchObject({ user: { email } });
    });

    it('cannot be an email nobody has', async () => {
      expect(await setBlocked(auth, email, true)).toBeUndefined();
    });
  });

  it('rejects a wrong code', async () => {
    await post('/sign-up/email', newUser);
    const response = await post('/email-otp/verify-email', {
      email,
      otp: 'wrong',
    });
    expect(response.statusCode).toBe(400);
  });

  // The app reads this answer, and tells the user to log in.
  it('gives no login for a code of a verified email', async () => {
    await signUp();
    await post('/email-otp/send-verification-otp', {
      email,
      type: 'email-verification',
    });
    const response = await post('/email-otp/verify-email', {
      email,
      otp: readCode(emails),
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toMatchObject({ token: null });
    expect(response.headers).not.toHaveProperty('set-auth-token');
  });

  it('stops a sign-up with a registered email', async () => {
    await signUp();
    const sentCount = emails.length;
    const response = await post('/sign-up/email', {
      ...newUser,
      email: 'ASHA@example.com',
    });

    expect(response.statusCode).toBe(422);
    expect(response.json()).toMatchObject({ code: 'USER_ALREADY_EXISTS' });
    expect(emails).toHaveLength(sentCount);
  });

  it('does not show on a password reset that an email is unknown', async () => {
    const response = await post('/email-otp/request-password-reset', { email });

    expect(response.statusCode).toBe(200);
    expect(emails).toHaveLength(0);
  });

  it('changes the password of a signed-in user', async () => {
    const token = await signUp();
    const change = { currentPassword: password, newPassword };

    expect((await post('/change-password', change)).statusCode).toBe(401);
    expect((await post('/change-password', change, token)).statusCode).toBe(
      200,
    );
    expect((await signIn(newPassword)).statusCode).toBe(200);
  });

  it.each([
    ['/sign-up/email', { ...newUser, password: 'weak-password' }],
    ['/sign-in/email', { email, password: 'weak-password' }],
    [
      '/email-otp/reset-password',
      { email, otp: '123456', password: 'weak-password' },
    ],
    [
      '/change-password',
      { currentPassword: password, newPassword: 'weak-password' },
    ],
  ])('refuses a weak password on %s', async (path, payload) => {
    const response = await post(path, payload);
    expect(response.statusCode).toBe(400);
    expect(response.json()).toMatchObject({ code: 'WEAK_PASSWORD' });
  });

  it('takes a leaked password only after the user accepts it', async () => {
    const leakedUser = { ...newUser, password: leakedPassword };
    const response = await post('/sign-up/email', leakedUser);
    expect(response.statusCode).toBe(400);
    expect(response.json()).toMatchObject({ code: 'PASSWORD_COMPROMISED' });
    expect(authTables).toMatchObject({ user: [], account: [] });

    const accepted = await post('/sign-up/email', leakedUser, undefined, {
      'x-accept-leaked-password': 'true',
    });
    expect(accepted.statusCode).toBe(200);
    expect(authTables).toMatchObject({
      account: [{ isPasswordChecked: true }],
    });
    // The login only waits for the code, as it is not checked for leaks.
    expect((await signIn(leakedPassword)).statusCode).toBe(403);
  });

  it('marks each new password as checked only when the check worked', async () => {
    const expectChecked = (isPasswordChecked: boolean) => {
      expect(authTables).toMatchObject({ account: [{ isPasswordChecked }] });
    };
    isOtherLeaked = undefined;
    const token = await signUp();
    expectChecked(false);

    isOtherLeaked = false;
    const change = { currentPassword: password, newPassword };
    expect((await post('/change-password', change, token)).statusCode).toBe(
      200,
    );
    expectChecked(true);

    isOtherLeaked = undefined;
    await post('/email-otp/request-password-reset', { email });
    const reset = { email, otp: readCode(emails), password };
    expect((await post('/email-otp/reset-password', reset)).statusCode).toBe(
      200,
    );
    expectChecked(false);
  });

  it('changes the name of a signed-in user', async () => {
    const token = await signUp();
    await post('/update-user', { name: 'Asha P' }, token);
    expect(await getSession(token)).toMatchObject({ user: { name: 'Asha P' } });
  });

  describe('email change', () => {
    const newEmail = 'new@example.com';
    const requestChange = async (payload: object, token?: string) =>
      post('/email-otp/request-email-change', payload, token);

    it('needs a session and an email nobody has', async () => {
      const token = await signUp();
      const taken = await requestChange({ newEmail: email }, token);

      expect((await requestChange({ newEmail })).statusCode).toBe(401);
      expect(taken.json()).toMatchObject({ code: 'USER_ALREADY_EXISTS' });
    });

    it('needs a code sent to the new email', async () => {
      const token = await signUp();
      await requestChange({ newEmail }, token);
      expect(emails.at(-1)?.to).toBe(newEmail);
      expect(await getSession(token)).toMatchObject({ user: { email } });

      const change = { newEmail, otp: readCode(emails) };
      await post('/email-otp/change-email', change, token);
      expect(await getSession(token)).toMatchObject({
        user: { email: newEmail },
      });
    });
  });

  it('deletes the account and leaves no row of it', async () => {
    const token = await signUp();
    expect(Object.values(authTables).map((table) => table.length)).toEqual([
      1, 1, 1,
    ]);
    expect((await post('/delete-user', { password }, token)).statusCode).toBe(
      200,
    );
    expect(authTables).toEqual({ user: [], session: [], account: [] });
    expect(await getSession(token)).toBeNull();
    expect((await signIn(password)).statusCode).toBe(401);
  });

  it('ends the logins of the other phones when the account is deleted', async () => {
    const token = await signUp();
    const otherLogin = await signIn(password);
    const otherToken = String(otherLogin.headers['set-auth-token']);
    expect(await getSession(otherToken)).not.toBeNull();

    await post('/delete-user', { password }, token);
    expect(await getSession(otherToken)).toBeNull();
  });

  it('refuses a token without a valid signature', async () => {
    const token = await signUp();
    expect(await getSession(token.split('.')[0] ?? '')).toBeNull();
  });

  // Reads the paths from Better Auth, so one that comes with an update fails here until it is used or closed.
  it('keeps every path the app does not use closed', async () => {
    const usedPaths = new Set<string | undefined>([
      // Functions for the server itself have no path, although their type says so.
      undefined,
      '/get-session',
      '/sign-out',
      '/sign-up/email',
      '/sign-in/email',
      '/update-user',
      '/change-password',
      '/delete-user',
      '/email-otp/send-verification-otp',
      '/email-otp/verify-email',
      '/email-otp/request-password-reset',
      '/email-otp/reset-password',
      '/email-otp/request-email-change',
      '/email-otp/change-email',
      // Cannot be closed by name. They do nothing without a login by another service or a link from an email.
      '/callback/:id',
      '/reset-password/:token',
    ]);
    const unusedPaths = Object.values(auth.api)
      .map((endpoint) => endpoint.path)
      .filter((path) => !usedPaths.has(path));
    const responses = await Promise.all(
      unusedPaths.map(async (path) => app.inject(`/api/auth${path}`)),
    );

    expect(unusedPaths).toContain('/sign-in/social');
    expect(
      unusedPaths.filter(
        (_path, index) => responses[index]?.body !== 'Not Found',
      ),
    ).toEqual([]);
  });

  it('refuses a name over 50 characters on a sign-up and a change', async () => {
    const token = await signUp();
    const name = 'A'.repeat(51);
    for (const response of await Promise.all([
      post('/sign-up/email', { ...newUser, email: 'new@example.com', name }),
      post('/update-user', { name }, token),
    ])) {
      expect(response.statusCode).toBe(400);
      expect(response.json()).toMatchObject({ code: 'NAME_TOO_LONG' });
    }
    const longest = await post('/update-user', { name: name.slice(1) }, token);
    expect(longest.statusCode).toBe(200);
  });

  it('refuses a body larger than any form of the app', async () => {
    const response = await post('/sign-up/email', {
      ...newUser,
      name: 'A'.repeat(20_000),
    });
    expect(response.statusCode).toBe(413);
  });

  it.each([
    '/sign-up/email',
    '/sign-in/email',
    '/sign-in/email/',
    '//sign-in/email',
    '/sign-in/%65mail',
    '/email-otp/send-verification-otp',
    '/email-otp/verify-email',
    '/email-otp/request-password-reset',
    '/email-otp/reset-password',
    '/email-otp/request-email-change',
    '/email-otp/change-email',
  ])('does not serve %s without the Turnstile check', async (path) => {
    const send = async (headers: Record<string, string>) =>
      app.inject({
        method: 'POST',
        url: `/api/auth${path}`,
        payload: { ...newUser, otp: '123456', type: 'forget-password' },
        headers,
      });

    const missing = await send({});
    const failed = await send({ 'x-captcha-response': 'failed' });

    expect(missing.json()).toMatchObject({ code: 'MISSING_RESPONSE' });
    expect(failed.json()).toMatchObject({ code: 'VERIFICATION_FAILED' });
    expect(emails).toHaveLength(0);
  });

  it('limits attempts per client, whatever address the client claims', async () => {
    const responses = await Promise.all(
      claimedAddresses.map(async (claimed) =>
        signInWith({ 'x-client-ip': claimed, 'x-forwarded-for': claimed }),
      ),
    );

    expect(countLimited(responses)).toBe(1);
  });

  it('limits the guesses of a password when an account is deleted', async () => {
    const token = await signUp();
    const responses = await Promise.all(
      Array.from({ length: 4 }, async () =>
        post('/delete-user', { password: newPassword }, token),
      ),
    );
    expect(countLimited(responses)).toBe(1);
  });

  it('counts each client behind the proxy on its own', async () => {
    // The proxy adds the real address at the end, after what the client claims.
    const signInFrom = async (address: string, claimed: string) =>
      signInWith({ 'x-forwarded-for': `${claimed}, ${address}` }, '172.18.0.2');
    const responses = await Promise.all(
      claimedAddresses.map(async (claimed) =>
        signInFrom('203.0.113.1', claimed),
      ),
    );
    const other = await signInFrom('203.0.113.2', '1.1.1.1');

    expect(countLimited(responses)).toBe(1);
    expect(other.statusCode).not.toBe(429);
  });
});
