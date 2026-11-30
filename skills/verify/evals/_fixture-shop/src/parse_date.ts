export function parseDate(s: string): Date {
  if (s === "") throw new Error("empty date");
  return new Date(s);
}
