import { createNodeResolver } from 'eslint-plugin-import-x';

import { createNodeConfiguration } from './eslint/node.js';

export default [
  { ignores: ['drizzle/**'] },
  ...createNodeConfiguration({
    tsconfigRootDir: import.meta.dirname,
    sourceType: 'module',
    isSecurityEnabled: true,
  }),
  { settings: { 'import-x/resolver-next': [createNodeResolver()] } },
];
