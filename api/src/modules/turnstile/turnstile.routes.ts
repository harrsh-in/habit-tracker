import type { FastifyPluginCallback } from 'fastify';

import { randomBytes } from 'node:crypto';

import { z } from 'zod';

import { noStore } from '../../lib/no-store';

// The app can have another theme than the phone, so it says which one it needs.
const themeSchema = z.enum(['auto', 'light', 'dark']).catch('auto');

// Turnstile runs only in a web page, so the app opens this one in a WebView. The app adds the `TurnstileChannel` object and gets {"isReady"}, then {"token"} or {"error"} from it.
function renderPage(
  siteKey: string,
  nonce: string,
  theme: z.infer<typeof themeSchema>,
): string {
  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nudge security check</title>
    <style>
      /* No background and no color-scheme, so the color of the app shows through. */
      body { margin: 0; }
    </style>
    <script nonce="${nonce}">
      // Turnstile looks for the callbacks on window, where a const is not.
      function send(message) { window.TurnstileChannel?.postMessage(JSON.stringify(message)); }
      function onToken(token) { send({ token }); }
      function onError(error) { send({ error }); }
      // The widget is about to show, so from here on the user can take as long as needed.
      function onReady() { send({ isReady: true }); }
      // Turnstile cannot report that its own script did not load.
      window.addEventListener('error', ({ target }) => { if (target !== window) onError('script'); }, true);
    </script>
    <script nonce="${nonce}" src="https://challenges.cloudflare.com/turnstile/v0/api.js?onload=onReady" async defer></script>
  </head>
  <body>
    <div class="cf-turnstile" data-sitekey="${siteKey}" data-theme="${theme}" data-size="flexible" data-callback="onToken" data-error-callback="onError"></div>
  </body>
</html>
`;
}

export const turnstileRoutes: FastifyPluginCallback<{ siteKey: string }> = (
  fastify,
  { siteKey },
  done,
) => {
  fastify.get<{ Querystring: { theme?: string } }>(
    '/turnstile',
    async (request, reply) => {
      const nonce = randomBytes(16).toString('base64');

      return reply
        .type('text/html; charset=utf-8')
        .headers({
          ...noStore,
          'content-security-policy': `script-src 'nonce-${nonce}' 'strict-dynamic'; frame-src https://challenges.cloudflare.com; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'`,
          'x-content-type-options': 'nosniff',
        })
        .send(
          renderPage(siteKey, nonce, themeSchema.parse(request.query.theme)),
        );
    },
  );
  done();
};
