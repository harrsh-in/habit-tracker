import { z } from 'zod';

// The same as in `mobile/lib/core/limits.dart` (user choice). A test of the app compares the two.
export const titleMaxLength = 50;
export const noteMaxLength = 200;
export const categoryNameMaxLength = 30;
export const unitMaxLength = 20;
export const nameMaxLength = 50;
export const maxAmount = 10_000_000;

// The number of a day, and the target it is judged by.
export const amountSchema = z.number().nonnegative().max(maxAmount);
export const targetSchema = z.number().positive().max(maxAmount);

const segmenter = new Intl.Segmenter('en', { granularity: 'grapheme' });

// Counts what the user sees as one character, as the app does: an emoji is one, although it has several code units. Stops at the limit, as counting all of a text of 4 MB takes 400 MB of memory.
export const isLongerThan = (text: string, maxLength: number) =>
  segmenter
    .segment(text)
    [Symbol.iterator]()
    .drop(maxLength)
    .some(() => true);

export const textUpTo = (maxLength: number) =>
  z
    .string()
    .refine((text) => !text.includes('\0') && !isLongerThan(text, maxLength), {
      error: `Must have at most ${maxLength} characters, and no NUL, which Postgres cannot store`,
    });
