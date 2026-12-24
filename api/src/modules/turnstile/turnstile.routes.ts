import type { FastifyPluginCallback } from 'fastify';

import { randomBytes } from 'node:crypto';

// Turnstile runs only in a web page, so the app opens this one in a WebView. The app adds the `TurnstileChannel` object and gets {"token"} or {"error"} from it.
function renderPage(siteKey: string, nonce: string): string {
  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nudge security check</title>
    <style>
      /* No background and no color-scheme, so the color of the app shows through. */
      body { display: grid; min-height: 100vh; margin: 0; place-items: center; }
    </style>
    <script nonce="${nonce}">
      // Turnstile looks for the callbacks on window, where a const is not.
      function send(message) { window.TurnstileChannel?.postMessage(JSON.stringify(message)); }
      function onToken(token) { send({ token }); }
      function onError(error) { send({ error }); }
    </script>
    <script nonce="${nonce}" src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>
  </head>
  <body>
    <div class="cf-turnstile" data-sitekey="${siteKey}" data-callback="onToken" data-error-callback="onError"></div>
  </body>
</html>
`;
}

export const turnstileRoutes: FastifyPluginCallback<{ siteKey: string }> = (
  fastify,
  { siteKey },
  done,
) => {
  fastify.get('/turnstile', async (_request, reply) => {
    const nonce = randomBytes(16).toString('base64');

    return reply
      .type('text/html; charset=utf-8')
      .headers({
        'cache-control': 'no-store',
        'content-security-policy': `script-src 'nonce-${nonce}' 'strict-dynamic'; frame-src https://challenges.cloudflare.com; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'`,
        'x-content-type-options': 'nosniff',
      })
      .send(renderPage(siteKey, nonce));
  });
  done();
};
