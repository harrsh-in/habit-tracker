import { DrizzleQueryError } from 'drizzle-orm/errors';
import { expect, it } from 'vitest';

import { serializeError } from './logger';

it('leaves the query parameters out of a logged database error', () => {
  const error = new DrizzleQueryError(
    'insert into accounts',
    ['password-hash'],
    new Error('connection lost'),
  );
  const logged = JSON.stringify(serializeError(error));

  expect(logged).toContain('connection lost');
  expect(logged).not.toContain('password-hash');
});
