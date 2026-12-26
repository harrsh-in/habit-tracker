import { z } from 'zod';

import { versionPattern } from './lib/version';

// The JSON key of a service account. The text of a broken one stays out of the error, as it is a secret.
const serviceAccountSchema = z
  .string()
  .transform((text, context): unknown => {
    try {
      return JSON.parse(text);
    } catch {
      context.addIssue('Is not JSON.');
      return z.NEVER;
    }
  })
  .pipe(z.looseObject({ client_email: z.string(), private_key: z.string() }));

const envSchema = z
  .object({
    NODE_ENV: z
      .enum(['development', 'test', 'production'])
      .default('development'),
    HOST: z.string().default('127.0.0.1'),
    PORT: z.coerce.number().int().positive().default(8000),
    LOG_LEVEL: z
      .enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace'])
      .default('info'),
    DATABASE_URL: z.url(),
    DATABASE_POOL_MAX: z.coerce.number().int().positive().default(10),
    DATABASE_STATEMENT_TIMEOUT_MS: z.coerce
      .number()
      .int()
      .positive()
      .default(30_000),
    REDIS_URL: z.url(),
    // How long the API waits for Redis at the start, such as after a reboot of the server.
    REDIS_STARTUP_RETRY_WINDOW_MS: z.coerce
      .number()
      .int()
      .positive()
      .default(30_000),
    BETTER_AUTH_URL: z.url(),
    // Allows http:// in BETTER_AUTH_URL. For local work only.
    ALLOW_INSECURE_ORIGINS: z.stringbool().default(false),
    BETTER_AUTH_SECRET: z.string().min(32),
    RESEND_API_KEY: z.string().min(1),
    EMAIL_FROM: z.string().min(1),
    TURNSTILE_SECRET_KEY: z.string().min(1),
    // Written into the HTML of the Turnstile page, so nothing else may be in it.
    TURNSTILE_SITE_KEY: z.string().regex(/^[\w-]+$/u),
    // "off" until the Google Cloud project is set up. "log" only writes down what "enforce" would refuse.
    PLAY_INTEGRITY_MODE: z.enum(['off', 'log', 'enforce']).default('off'),
    // Of the Google Cloud project that Play Console is linked to.
    PLAY_INTEGRITY_SERVICE_ACCOUNT: serviceAccountSchema.optional(),
    // Of the account that Play Console lets read and acknowledge purchases. Without it no purchase can be checked.
    PLAY_BILLING_SERVICE_ACCOUNT: serviceAccountSchema.optional(),
    // The Pub/Sub pull subscription of the notifications of Google Play. Without it none is read and no unpaid account is deleted.
    PLAY_NOTIFICATIONS_SUBSCRIPTION: z
      .string()
      .regex(/^projects\/[^/]+\/subscriptions\/[^/]+$/u)
      .optional(),
    // The oldest Android app that may still use the API, once IS_FORCE_UPDATE_ENABLED is true. Never above the release that is live in Google Play, or everybody is locked out.
    MIN_ANDROID_VERSION: z.string().regex(versionPattern).default('0.0.0'),
    IS_FORCE_UPDATE_ENABLED: z.stringbool().default(false),
  })
  .refine(
    (env) =>
      env.PLAY_INTEGRITY_MODE === 'off' || env.PLAY_INTEGRITY_SERVICE_ACCOUNT,
    {
      path: ['PLAY_INTEGRITY_SERVICE_ACCOUNT'],
      error: 'Needed unless PLAY_INTEGRITY_MODE is off.',
    },
  )
  .refine(
    (env) =>
      env.ALLOW_INSECURE_ORIGINS || env.BETTER_AUTH_URL.startsWith('https://'),
    {
      path: ['BETTER_AUTH_URL'],
      error: 'Must start with https://, unless ALLOW_INSECURE_ORIGINS is true.',
    },
  );

export type ApiEnv = z.infer<typeof envSchema>;

export function parseEnv(source: NodeJS.ProcessEnv): ApiEnv {
  return envSchema.parse(source);
}
