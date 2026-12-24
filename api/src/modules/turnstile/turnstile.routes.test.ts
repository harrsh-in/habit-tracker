import { createContext, runInContext } from 'node:vm';

import { expect, it } from 'vitest';

import { buildTestApp } from '../../test/build-test-app';

it('serves the widget and lets only its own scripts run', async () => {
  const { app } = buildTestApp();
  const pages = await Promise.all([
    app.inject('/turnstile'),
    app.inject('/turnstile'),
  ]);
  const nonces = pages.map(({ body, headers }) => {
    const nonce = /nonce="([^"]+)"/u.exec(body)?.[1] ?? '';
    expect(headers['content-security-policy']).toContain(`'nonce-${nonce}'`);
    expect(body).toContain('data-sitekey="turnstile-site-key"');
    return nonce;
  });

  expect(nonces[0]).not.toBe(nonces[1]);
  await app.close();
});

it.each([
  ['data-callback', { token: 'passed' }],
  ['data-error-callback', { error: 'passed' }],
])('tells the app what Turnstile gives to %s', async (attribute, message) => {
  const { app } = buildTestApp();
  const { body } = await app.inject('/turnstile');
  await app.close();
  const script = /<script nonce="[^"]+">(.+?)<\/script>/su.exec(body)?.[1];
  const callback = body.split(`${attribute}="`)[1]?.split('"')[0];

  const messages: string[] = [];
  const page = createContext({
    TurnstileChannel: {
      postMessage: (sent: string) => messages.push(sent),
    },
  });
  runInContext(`globalThis.window = globalThis; ${script}`, page);
  // The way Turnstile finds a callback: by its name on window.
  runInContext(`window['${callback}']('passed')`, page);

  expect(messages).toEqual([JSON.stringify(message)]);
});
