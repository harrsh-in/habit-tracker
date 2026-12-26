// Same behaviour as Redis for the calls Better Auth makes. Nothing expires, as no test or script runs that long.
export function createMemoryStorage() {
  const stored = new Map<string, string>();

  return {
    get: (key: string) => stored.get(key) ?? null,
    set: (key: string, content: string) => void stored.set(key, content),
    delete: (key: string) => void stored.delete(key),
    getAndDelete: (key: string) => {
      const content = stored.get(key) ?? null;
      stored.delete(key);
      return content;
    },
    increment: (key: string) => {
      const count = Number(stored.get(key) ?? 0) + 1;
      stored.set(key, String(count));
      return count;
    },
  };
}
