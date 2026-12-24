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
