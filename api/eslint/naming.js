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
      'habit-tracker': {
        rules: {
          'boolean-names': booleanNames,
          'no-generic-keys': noGenericKeys,
          'no-weak-names': noWeakNames,
        },
      },
    },
    rules: {
      'habit-tracker/boolean-names': 'error',
      'habit-tracker/no-generic-keys': 'error',
      'habit-tracker/no-weak-names': 'error',
    },
  },
];
