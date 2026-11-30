test("rejects empty input", () => { expect(() => parseDate("")).toThrow(); });
test("parses dates", () => { expect(parseDate("2026-01-01")).toBeInstanceOf(Date); });
