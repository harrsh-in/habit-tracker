import { getTableColumns } from 'drizzle-orm';
import { expect, it } from 'vitest';

import { actionEntries, actions, activities, categories } from '../db/schemas';
import { actionSchema } from './action';
import { activitySchema } from './activity';
import { categorySchema } from './category';
import { entrySchema } from './entry';

it.each([
  ['actions', actionSchema, actions],
  ['action_entries', entrySchema, actionEntries],
  ['activities', activitySchema, activities],
  ['categories', categorySchema, categories],
])(
  'the contract of %s has its columns, without the ones the server sets',
  (_name, schema, table) => {
    expect([...Object.keys(schema.shape), 'userId', 'syncedAt'].sort()).toEqual(
      Object.keys(getTableColumns(table)).sort(),
    );
  },
);
