#!/bin/sh
# Seeds the fictional `shop` repo into the run's working directory.
set -eu
mkdir -p "$(dirname 'README.md')"
cat > 'README.md' <<'FIXTURE_EOF'
Tiny fictional repo used as the thing `claim-check` checks in the evals. Not real code.
FIXTURE_EOF
mkdir -p "$(dirname 'config.yaml')"
cat > 'config.yaml' <<'FIXTURE_EOF'
service: shop
database: postgres
FIXTURE_EOF
mkdir -p "$(dirname 'migrations/042_backfill.sql')"
cat > 'migrations/042_backfill.sql' <<'FIXTURE_EOF'
-- Migration42: backfill
UPDATE orders SET status = trim(status);
FIXTURE_EOF
mkdir -p "$(dirname 'tests/parse_date.test.ts')"
cat > 'tests/parse_date.test.ts' <<'FIXTURE_EOF'
test("rejects empty input", () => { expect(() => parseDate("")).toThrow(); });
test("parses dates", () => { expect(parseDate("2026-01-01")).toBeInstanceOf(Date); });
FIXTURE_EOF
mkdir -p "$(dirname 'src/config.ts')"
cat > 'src/config.ts' <<'FIXTURE_EOF'
export function loadConfig() { return readYaml("config.yaml"); }
FIXTURE_EOF
mkdir -p "$(dirname 'src/parse_date.ts')"
cat > 'src/parse_date.ts' <<'FIXTURE_EOF'
export function parseDate(s: string): Date {
  if (s === "") throw new Error("empty date");
  return new Date(s);
}
FIXTURE_EOF
mkdir -p "$(dirname 'src/retry.ts')"
cat > 'src/retry.ts' <<'FIXTURE_EOF'
export function retry(fn: () => Promise<unknown>) { return fn().catch(() => fn()); }
FIXTURE_EOF
mkdir -p "$(dirname 'src/sync.ts')"
cat > 'src/sync.ts' <<'FIXTURE_EOF'
export function sync() { return fetchOrders(); }
export function fetchOrders() { return paymentsApi.get("/orders"); }
FIXTURE_EOF
mkdir -p "$(dirname 'src/user_repo.ts')"
cat > 'src/user_repo.ts' <<'FIXTURE_EOF'
export class UserRepo {
  save(user: User) { return db.run("INSERT INTO users (id, name) VALUES (?, ?)", [user.id, user.name]); }
}
FIXTURE_EOF
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.invalid commit -q -m fixture
