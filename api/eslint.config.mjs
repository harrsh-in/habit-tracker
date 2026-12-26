import { createNodeResolver } from 'eslint-plugin-import-x';

import { createNodeConfiguration } from './eslint/node.js';

export default [
  { ignores: ['drizzle/**'] },
  ...createNodeConfiguration({
    tsconfigRootDir: import.meta.dirname,
    sourceType: 'module',
    isSecurityEnabled: true,
  }),
  {
    // Better Auth fixes this column name.
    files: ['src/db/schemas/auth.ts', 'src/modules/auth/create-pro-account.ts'],
    rules: { 'nudge/boolean-names': ['error', { allow: ['emailVerified'] }] },
  },
  {
    // Pub/Sub names the body of a message.
    files: [
      'src/modules/purchases/notifications.ts',
      'src/test/fake-google.ts',
    ],
    rules: { 'nudge/no-generic-keys': ['error', { allow: ['data'] }] },
  },
  {
    // These loops do one step after the other on purpose.
    files: [
      'src/modules/purchases/notifications.ts',
      'src/modules/purchases/delete-unpaid.ts',
    ],
    rules: { 'no-await-in-loop': 'off' },
  },
  {
    // The name is set in Infisical.
    files: ['src/config.ts'],
    rules: {
      'nudge/boolean-names': ['error', { allow: ['ALLOW_INSECURE_ORIGINS'] }],
    },
  },
  {
    // Drizzle leaves out the columns that are false here.
    files: ['src/modules/sync/pull.service.ts'],
    rules: {
      'nudge/boolean-names': ['error', { allow: ['userId', 'change'] }],
    },
  },
  {
    // Fastify logs its errors under this key.
    files: ['src/lib/logger.ts'],
    rules: { 'nudge/no-generic-keys': ['error', { allow: ['err'] }] },
  },
  { settings: { 'import-x/resolver-next': [createNodeResolver()] } },
];
