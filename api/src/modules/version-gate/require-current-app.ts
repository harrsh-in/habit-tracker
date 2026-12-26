import type { VersionGate } from '../../contracts/version-gate';
import type { onRequestHookHandler } from 'fastify';

import { AppError } from '../../lib/errors';
import { isOlderVersion } from '../../lib/version';

// What an old app, or anything that is not the app, may always reach. The Turnstile page opens in a WebView, which sends no header of the app.
const openPaths = new Set(['/app-config', '/live', '/health', '/turnstile']);

// Refuses an app older than the oldest one allowed. A request with no version passes, as every released app sends one.
export const requireCurrentApp =
  ({
    minAndroidVersion,
    isForceUpdateEnabled,
  }: VersionGate): onRequestHookHandler =>
  ({ headers, routeOptions }, _reply, done) => {
    const version = headers['x-app-version'];
    const isTooOld =
      isForceUpdateEnabled &&
      !openPaths.has(routeOptions.url ?? '') &&
      headers['x-app-platform'] === 'android' &&
      typeof version === 'string' &&
      isOlderVersion(version, minAndroidVersion);
    done(
      isTooOld
        ? new AppError('FORCE_UPDATE_REQUIRED', 'Update the app to go on', 426)
        : undefined,
    );
  };
