import {
  boolean,
  index,
  pgEnum,
  pgTable,
  text,
  timestamp,
} from 'drizzle-orm/pg-core';

import { planSchema, purchaseStatusSchema } from '../../contracts/purchase';
import { ownerId } from './auth';

export const purchasePlan = pgEnum('purchase_plan', planSchema.enum);
export const purchaseStatus = pgEnum(
  'purchase_status',
  purchaseStatusSchema.enum,
);

// What Google Play says about each purchase of a user. It goes with the account, so a restore can give the purchase to a new one.
export const purchases = pgTable(
  'purchases',
  {
    purchaseToken: text().primaryKey(),
    userId: ownerId(),
    plan: purchasePlan().notNull(),
    status: purchaseStatus().notNull(),
    // Null for a lifetime purchase, and for a subscription that is not paid yet.
    paidUntil: timestamp({ withTimezone: true }),
    isRenewing: boolean().notNull(),
  },
  (table) => [index().on(table.userId)],
);
