import { booleanNames } from './boolean-names.js';
import { noGenericKeys } from './no-generic-keys.js';
import { noWeakNames } from './no-weak-names.js';

/**
 * The local naming rules: boolean prefixes, banned generic keys and weak variable names.
 * @type {import("eslint").Linter.Config[]}
 */
export const namingConfiguration = [
  {
    plugins: {
      nudge: {
        rules: {
          'boolean-names': booleanNames,
          'no-generic-keys': noGenericKeys,
          'no-weak-names': noWeakNames,
        },
      },
    },
    rules: {
      'nudge/boolean-names': 'error',
      'nudge/no-generic-keys': 'error',
      'nudge/no-weak-names': 'error',
    },
  },
];
