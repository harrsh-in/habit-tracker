import type { ApiEnv } from '../../config';
import type { SendEmail } from '../../lib/email';
import type { CheckIntegrity } from '../integrity/integrity-check';
import type { PurchaseDependencies } from '../purchases/purchases.service';
import type { BetterAuthOptions, SecondaryStorage } from 'better-auth';
import type { drizzleAdapter } from 'better-auth/adapters/drizzle';
import type { FastifyBaseLogger } from 'fastify';

import { BASE_ERROR_CODES, betterAuth } from 'better-auth';
import { APIError, createAuthMiddleware } from 'better-auth/api';
import { bearer, captcha, emailOTP } from 'better-auth/plugins';
import { z } from 'zod';

import { isLongerThan, nameMaxLength } from '../../contracts/limits';
import { stopRenewals } from '../purchases/purchases.service';
import { bodyField } from './body-field';
import { isPasswordLeaked } from './leaked-password';
import { passwordSchemas, signInPath } from './password';
import { refuseBlocked, refuseBlockedLogin } from './refuse-blocked';

const weakPasswordError = {
  code: 'WEAK_PASSWORD',
  message: 'Password does not meet the rules',
};
const leakedPasswordError = {
  code: 'PASSWORD_COMPROMISED',
  message: 'Password was found in a data leak',
};
const untrustedAppError = {
  code: 'INTEGRITY_FAILED',
  message: 'The app could not be verified',
};
const longNameError = {
  code: 'NAME_TOO_LONG',
  message: `Name has more than ${nameMaxLength} characters`,
};

// The auth route writes the address Fastify saw into this header, so a client cannot fake its own.
export const clientIpHeader = 'x-client-ip';

// The app sends it as "true" when the user keeps a leaked password after the warning (user choice).
const acceptLeakHeader = 'x-accept-leaked-password';

// Every path that works without a session. The rest needs a token.
const publicPaths = ['/sign-up/*', '/sign-in/*', '/email-otp/*'];

// What the app does not use: other ways to sign in, the link versions of what it does with codes, the list of logins and the status pages.
const unusedPaths = [
  '/sign-in/email-otp',
  '/sign-in/social',
  '/link-social',
  '/unlink-account',
  '/list-accounts',
  '/account-info',
  '/refresh-token',
  '/get-access-token',
  '/forget-password/email-otp',
  '/request-password-reset',
  '/reset-password',
  '/send-verification-email',
  '/verify-email',
  '/change-email',
  '/delete-user/callback',
  '/email-otp/check-verification-otp',
  '/verify-password',
  '/list-sessions',
  '/update-session',
  '/revoke-session',
  '/revoke-sessions',
  '/revoke-other-sessions',
  '/ok',
  '/error',
];

const codeMinutes = 5;
const secondsPerDay = 86_400;

// Codes for any other purpose are not in use, so no email goes out for them.
const codeSubjects: Partial<Record<string, string>> = {
  'email-verification': 'Verify your email for Nudge',
  'forget-password': 'Reset your Nudge password',
  'change-email': 'Confirm your new email for Nudge',
};

// The paths that take an email nobody may have yet. Better Auth reports any other problem with the body itself.
const emailSchema = z.email().toLowerCase();
const emailFieldSchema = bodyField('email', emailSchema);
const newEmailSchemas: Partial<Record<string, z.ZodType<string>>> = {
  '/sign-up/email': emailFieldSchema,
  '/email-otp/request-email-change': bodyField('newEmail', emailSchema),
};

// Better Auth has no limit of its own. It reports any other problem with the name itself.
const namePaths = ['/sign-up/email', '/update-user'];
const longNameSchema = bodyField(
  'name',
  z.string().refine((name) => isLongerThan(name, nameMaxLength)),
);

interface AuthDependencies {
  database: ReturnType<typeof drizzleAdapter>;
  secondaryStorage: SecondaryStorage;
  env: Pick<
    ApiEnv,
    'BETTER_AUTH_SECRET' | 'BETTER_AUTH_URL' | 'TURNSTILE_SECRET_KEY'
  >;
  sendEmail: SendEmail;
  checkIntegrity: CheckIntegrity;
  // To stop what a deleted account would still be charged for.
  billing: PurchaseDependencies;
  logger: FastifyBaseLogger;
}

export type Auth = ReturnType<typeof createAuth>;

type DatabaseHooks = NonNullable<BetterAuthOptions['databaseHooks']>;
type SaveAccountHook = NonNullable<
  NonNullable<NonNullable<DatabaseHooks['account']>['update']>['before']
>;

// The return type is inferred, because Better Auth builds it from the options.
export function createAuth({
  env,
  database,
  secondaryStorage,
  sendEmail,
  checkIntegrity,
  billing,
  logger,
}: AuthDependencies) {
  // Requests whose new password was checked for leaks. The hook runs when that password is saved.
  const checkedRequests = new WeakSet<Request>();
  const markPassword: SaveAccountHook = async ({ password }, context) => {
    if (typeof password !== 'string') return;

    // A blocked user cannot set a new password. That would end the old logins, and the server could no longer tell their phones.
    const email = emailFieldSchema.safeParse(context?.body).data;
    if (context && email !== undefined) {
      const found =
        await context.context.internalAdapter.findUserByEmail(email);
      refuseBlocked(found?.user);
    }

    const request = context?.request;
    const change: Awaited<ReturnType<SaveAccountHook>> = {
      data: {
        isPasswordChecked:
          request !== undefined && checkedRequests.has(request),
      },
    };
    return change;
  };

  // Refuses a request without a login that does not come from the real app. Calls of the server itself have no request.
  const refuseUntrustedApp = async (
    path: string,
    headers: Headers | undefined,
    request: Request | undefined,
  ) => {
    const isGuarded =
      request !== undefined &&
      publicPaths.some((publicPath) =>
        path.startsWith(publicPath.slice(0, -1)),
      );
    if (isGuarded && !(await checkIntegrity(path, headers))) {
      throw APIError.from('FORBIDDEN', untrustedAppError);
    }
  };

  const options = {
    appName: 'Nudge',
    baseURL: env.BETTER_AUTH_URL,
    secret: env.BETTER_AUTH_SECRET,
    database,
    secondaryStorage,
    // Postgres keeps the sessions, so a Redis restart signs nobody out.
    session: { storeSessionInDatabase: true, expiresIn: 30 * secondsPerDay },
    emailAndPassword: {
      enabled: true,
      requireEmailVerification: true,
      revokeSessionsOnPasswordReset: true,
    },
    emailVerification: {
      autoSignInAfterVerification: true,
      sendOnSignIn: true,
    },
    // Google Play and the GDPR require a way to delete the account. The rows are erased, never only marked as deleted (user choice).
    user: {
      deleteUser: {
        enabled: true,
        // Fails while Google Play does not answer, so no account is gone and still charged (user choice).
        beforeDelete: async ({ id }) =>
          stopRenewals(billing, id, { isFinal: true }),
      },
      additionalFields: {
        blockedAt: { type: 'date', required: false, input: false },
      },
    },
    account: {
      additionalFields: {
        isPasswordChecked: {
          type: 'boolean',
          defaultValue: false,
          input: false,
        },
      },
    },
    databaseHooks: {
      account: {
        create: { before: markPassword },
        update: { before: markPassword },
      },
      session: {
        // Runs after the password or the code is proven, so only the owner learns that the account is blocked.
        create: {
          before: async ({ userId }, context) => {
            refuseBlocked(
              await context?.context.internalAdapter.findUserById(userId),
            );
          },
        },
      },
    },
    rateLimit: {
      enabled: true,
      storage: 'secondary-storage',
      // It takes a password, but Better Auth limits only the other paths that do.
      customRules: { '/delete-user': { window: 10, max: 3 } },
    },
    disabledPaths: unusedPaths,
    hooks: {
      before: createAuthMiddleware(async (endpoint) => {
        const { path, context, headers, request } = endpoint;
        const body: unknown = endpoint.body;

        // Better Auth takes the token from either place.
        await refuseBlockedLogin(
          [
            headers?.get('authorization')?.replace(/^bearer /iu, ''),
            endpoint.getCookie(context.authCookies.sessionToken.name),
          ],
          async (token) => context.internalAdapter.findSession(token),
        );

        // After Turnstile and the rate limit, so bots cannot use up the daily quota of Google.
        await refuseUntrustedApp(path, headers, request);

        const password = passwordSchemas[path]?.safeParse(body);
        if (password?.success === false) {
          throw APIError.from('BAD_REQUEST', weakPasswordError);
        }

        if (
          namePaths.includes(path) &&
          longNameSchema.safeParse(body).success
        ) {
          throw APIError.from('BAD_REQUEST', longNameError);
        }

        // Better Auth hides that an email is taken, and the user would wait for a code that never comes.
        const email = newEmailSchemas[path]?.safeParse(body).data;
        if (
          email !== undefined &&
          (await context.internalAdapter.findUserByEmail(email))
        ) {
          throw APIError.from(
            'UNPROCESSABLE_ENTITY',
            BASE_ERROR_CODES.USER_ALREADY_EXISTS,
          );
        }

        // A login is not checked, or its user could not get in to change the password.
        if (password && request && path !== signInPath) {
          const isLeaked = await isPasswordLeaked(password.data);
          if (isLeaked === true && headers?.get(acceptLeakHeader) !== 'true') {
            throw APIError.from('BAD_REQUEST', leakedPasswordError);
          }
          if (isLeaked === undefined) {
            logger.warn({ path }, 'Password was not checked for leaks');
          } else {
            checkedRequests.add(request);
          }
        }
      }),
    },
    plugins: [
      bearer({ requireSignature: true }),
      captcha({
        provider: 'cloudflare-turnstile',
        secretKey: env.TURNSTILE_SECRET_KEY,
        endpoints: publicPaths,
      }),
      emailOTP({
        disableSignUp: true,
        changeEmail: { enabled: true },
        expiresIn: codeMinutes * 60,
        overrideDefaultEmailVerification: true,
        storeOTP: 'hashed',
        sendVerificationOTP: async ({ email, otp, type }) => {
          const subject = codeSubjects[type];
          if (subject !== undefined) {
            // Not awaited, so the response time does not show whether the email is registered.
            sendEmail({
              to: email,
              subject,
              text: `Your code is ${otp}. It works for ${codeMinutes} minutes.\n\nIf you did not ask for it, ignore this email.`,
            }).catch((error: unknown) => {
              logger.error({ error, type }, 'Code email was not sent');
            });
          }
          return Promise.resolve();
        },
      }),
    ],
    advanced: {
      database: { generateId: 'uuid', joins: true },
      ipAddress: { ipAddressHeaders: [clientIpHeader] },
    },
    logger: {
      // The level stays unset, which means warn: "info" logs email addresses, and any set level also prints to the console.
      log: (level, message, ...details: unknown[]) => {
        const error = details.find((detail) => detail instanceof Error);
        logger[level](error ? { error } : { details }, message);
      },
    },
  } satisfies BetterAuthOptions;

  return betterAuth(options);
}
