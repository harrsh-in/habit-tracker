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
    files: ['src/db/schemas/auth.ts'],
    rules: { 'nudge/boolean-names': ['error', { allow: ['emailVerified'] }] },
  },
  {
    // The name is set in Infisical.
    files: ['src/config.ts'],
    rules: {
      'nudge/boolean-names': ['error', { allow: ['ALLOW_INSECURE_ORIGINS'] }],
    },
  },
  {
    // Fastify logs its errors under this key.
    files: ['src/lib/logger.ts'],
    rules: { 'nudge/no-generic-keys': ['error', { allow: ['err'] }] },
  },
  { settings: { 'import-x/resolver-next': [createNodeResolver()] } },
];
