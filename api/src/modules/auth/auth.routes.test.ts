import type { Email } from '../../lib/email';
import type { FastifyInstance } from 'fastify';

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { buildTestApp } from '../../test/build-test-app';

const email = 'asha@example.com';
const password = 'first-password';
const newPassword = 'second-password';
const newUser = { name: 'Asha', email, password };
const passedCheck = { 'x-captcha-response': 'passed' };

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
  let emails: Email[];

  beforeEach(() => {
    ({ app, emails } = buildTestApp());
  });
  afterEach(async () => app.close());

  const post = async (path: string, payload: object, token?: string) =>
    app.inject({
      method: 'POST',
      url: `/api/auth${path}`,
      payload,
      headers: {
        ...passedCheck,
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
  const readCode = () => /\d{6}/u.exec(emails.at(-1)?.text ?? '')?.[0];
  const signIn = async (chosenPassword: string) =>
    post('/sign-in/email', { email, password: chosenPassword });

  // Returns the signed token the app sends with each later request.
  const signUp = async () => {
    await post('/sign-up/email', newUser);
    const response = await post('/email-otp/verify-email', {
      email,
      otp: readCode(),
    });
    return String(response.headers['set-auth-token']);
  };

  it('signs in only after the email is verified', async () => {
    const signedUp = await post('/sign-up/email', newUser);
    expect(signedUp.json()).toMatchObject({ token: null });
    expect((await signIn(password)).statusCode).toBe(403);

    const verified = await post('/email-otp/verify-email', {
      email,
      otp: readCode(),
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
      otp: readCode(),
      password: newPassword,
    });

    expect(reset.statusCode).toBe(200);
    expect(await getSession(token)).toBeNull();
    expect((await signIn(password)).statusCode).toBe(401);
    expect((await signIn(newPassword)).statusCode).toBe(200);
  });

  it('rejects a wrong code', async () => {
    await post('/sign-up/email', newUser);
    const response = await post('/email-otp/verify-email', {
      email,
      otp: 'wrong',
    });
    expect(response.statusCode).toBe(400);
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

  it('deletes the account', async () => {
    const token = await signUp();
    expect((await post('/delete-user', { password }, token)).statusCode).toBe(
      200,
    );
    expect(await getSession(token)).toBeNull();
    expect((await signIn(password)).statusCode).toBe(401);
  });

  it('refuses a token without a valid signature', async () => {
    const token = await signUp();
    expect(await getSession(token.split('.')[0] ?? '')).toBeNull();
  });

  it.each([
    '/sign-in/email-otp',
    '/request-password-reset',
    '/send-verification-email',
  ])('keeps the unused path %s closed', async (path) => {
    expect((await post(path, { email })).statusCode).toBe(404);
  });

  it.each([
    '/sign-up/email',
    '/sign-in/email',
    '/sign-in/email/',
    '//sign-in/email',
    '/sign-in/%65mail',
    '/email-otp/send-verification-otp',
    '/email-otp/check-verification-otp',
    '/email-otp/verify-email',
    '/email-otp/request-password-reset',
    '/email-otp/reset-password',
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
      ['1.1.1.1', '2.2.2.2', '3.3.3.3', '4.4.4.4'].map(async (claimed) =>
        app.inject({
          method: 'POST',
          url: '/api/auth/sign-in/email',
          payload: { email, password },
          headers: {
            ...passedCheck,
            'x-client-ip': claimed,
            'x-forwarded-for': claimed,
          },
        }),
      ),
    );
    const limited = responses.filter(({ statusCode }) => statusCode === 429);

    expect(limited).toHaveLength(1);
  });
});
