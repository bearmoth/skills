export function retry(fn: () => Promise<unknown>) { return fn().catch(() => fn()); }
