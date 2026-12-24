import { createContext, runInContext } from 'node:vm';

import { describe, expect, it } from 'vitest';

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
  ['?theme=dark', 'dark'],
  ['?theme="><script>', 'auto'],
  ['', 'auto'],
])('takes the theme from %s', async (query, theme) => {
  const { app } = buildTestApp();
  const { body } = await app.inject(`/turnstile${query}`);
  await app.close();
  expect(body).toContain(`data-theme="${theme}"`);
});

describe('messages to the app', () => {
  // Runs the script of the page in a window of its own.
  const openPage = async () => {
    const { app } = buildTestApp();
    const { body } = await app.inject('/turnstile');
    await app.close();
    const script = /<script nonce="[^"]+">(.+?)<\/script>/su.exec(body)?.[1];

    const messages: string[] = [];
    const page = createContext({
      TurnstileChannel: {
        postMessage: (sent: string) => messages.push(sent),
      },
    });
    runInContext(
      `globalThis.window = globalThis;
      globalThis.addEventListener = (_type, listener) => { window.onFailure = listener; };
      ${script}`,
      page,
    );
    return { body, page, messages };
  };

  it.each([
    ['data-callback="', { token: 'passed' }],
    ['data-error-callback="', { error: 'passed' }],
    ['api.js?onload=', { isReady: true }],
  ])('sends what Turnstile gives to %s', async (attribute, message) => {
    const { body, page, messages } = await openPage();
    const callback = body.split(attribute)[1]?.split('"')[0];
    // The way Turnstile finds a callback: by its name on window.
    runInContext(`window['${callback}']('passed')`, page);
    expect(messages).toEqual([JSON.stringify(message)]);
  });

  it('says that the script of Turnstile did not load', async () => {
    const { page, messages } = await openPage();
    // An error in a script comes from window, a file that did not load from its tag.
    runInContext('onFailure({ target: window })', page);
    expect(messages).toEqual([]);
    runInContext('onFailure({ target: {} })', page);
    expect(messages).toEqual(['{"error":"script"}']);
  });
});
