import { z } from 'zod';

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
  })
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
