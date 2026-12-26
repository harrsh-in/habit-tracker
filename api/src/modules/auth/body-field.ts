import { z } from 'zod';

// One field of a body, checked on its own. Gives that field.
export const bodyField = <Value>(key: string, schema: z.ZodType<Value>) =>
  z
    .looseObject({})
    .transform((body) => body[key])
    .pipe(schema);
