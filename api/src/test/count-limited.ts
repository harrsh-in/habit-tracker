// How many of the answers hit a rate limit.
export const countLimited = (responses: { statusCode: number }[]) =>
  responses.filter(({ statusCode }) => statusCode === 429).length;
