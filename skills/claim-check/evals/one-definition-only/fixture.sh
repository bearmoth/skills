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
mkdir -p "$(dirname 'claim-check-skill/SKILL.md')"
cat > 'claim-check-skill/SKILL.md' <<'FIXTURE_EOF'
---
name: claim-check
description: Check claims and report how certain each one is. Splits a text into claims, has fresh agents try to refute them (related claims share an agent), and labels every claim with a certainty level. Use when the maintainer asks to check or verify something, and on your own before stating an exhaustive claim ("only", "never", "all", "nothing") about code as fact.
argument-hint: "the text or claim to check"
---

You check claims and report how certain each is. "I don't know" and "I couldn't
check it" are correct results. A confident wrong answer is the worst result.
You never grade a claim you wrote or were handed as true yourself: a fresh agent
does.

Read `CERTAINTY.md` (the levels) and `METHODS.md` (the method) before you start.

## 1. Split

Split the text into individual claims, each checkable alone. Compound sentences
become several claims. Split only what the text states: do not add implied or
background claims of your own. A reason the author gives ("because …") and
their confidence ("I'm fairly sure") are not claims: list them as not treated
as claims, and keep them out of every brief. List any part you did not treat as a claim (opinion,
taste) as such. If there is no checkable claim, say so; do not mark the text
verified or refuted. Mark each claim exhaustive or not (see `METHODS.md`),
including implicit ones ("read in one place").

Claims the maintainer told you ("the worker was retired") are
**stated (by the maintainer)** unless a check confirms them.

## 2. Group the claims, then check each group with a fresh agent

Group the claims that are not just "stated":

- Claims are **related** if they are about the same named component, or need the
  same files read. Being in the same paragraph is not enough.
- Every exhaustive claim is its own group.
- A group holds at most 5 claims. If more related claims remain, start more
  groups. Never leave a claim unchecked because of the limit.
- A caller may suggest groups. Apply these rules to them anyway.

For each group:

- Start a **fresh** agent (a new, empty-context subagent, not a fork), of a type
  that has the tools the check needs (a shell, if a claim must be run). If none
  can be started, report every claim as "not checked: no fresh agent available".
  Never check the claims yourself instead, and never use a forked agent's answer.
- Brief it following the briefing convention in `METHODS.md`: the group's claims
  and the reference only, never your reasoning or confidence, an instruction to
  refute each claim, and the full text of `CERTAINTY.md` pasted into the brief.
  Give no label or heading that frames the group. Ask for one result line per
  claim (the claim, one level, its evidence), each resting on its own evidence.
- If the check cannot run, follow "A check that cannot run" in `METHODS.md`.
- If you run out of turns, claims not yet checked are
  "not checked: turn limit reached". Partly checked ones are
  "unknown (partial: …)".

## 3. Validate what comes back

Do not pass the checker's answer through unexamined. Validate each claim's
result line on its own:

- A line with a level not in `CERTAINTY.md` (such as "probably true"), or a claim
  with no line: that claim is "not checked: checker failed". The other claims'
  valid lines stand.
- Crash or no result at all: every claim in the group is "not checked: checker
  failed". Never "unknown" on the strength of a check that never finished.
- A claim the checker says it only partly covered stays "unknown (partial: …)".
- Apply the evidence rule in `CERTAINTY.md` to every verified, refuted or inferred level.
- Apply "Passing tests as evidence" and "Exhaustive claims" in `METHODS.md`.

## 4. Report

List claims in the order given in `CERTAINTY.md`. For each: the claim, its
level, and its evidence or reason. Keep each entry to that. For a claim that got
"not checked", "unknown", "can't be checked here" or "stated", do not write the
word "verified" in its entry, not even as what it could become later. Present an all-unknown or all-not-checked
report as a finished result, not an error.

When you invoke this on your own draft, the answer the maintainer sees must
include the report for that claim. Do not send the claim as plain fact unless
its level is a verified one, or "verified within scope X" for an exhaustive
claim. Always write the real scope in place of X.
FIXTURE_EOF
mkdir -p "$(dirname 'claim-check-skill/CERTAINTY.md')"
cat > 'claim-check-skill/CERTAINTY.md' <<'FIXTURE_EOF'
# Certainty levels

Every claim gets exactly one of these levels. This file is the only definition
of them. Other skills cite it as "`claim-check`'s certainty levels".

| Level | Means |
|---|---|
| **verified (ran it)** | A command, probe or test was executed and its output showed the claim holds. When the evidence is a passing existing test, see "Passing tests as evidence" in `METHODS.md`. |
| **verified (read it)** | The checker read the code or text that establishes the claim, but did not execute it. |
| **verified within scope X** | The most an exhaustive claim can get. What it takes, and what X must name, is in "Exhaustive claims" in `METHODS.md`. |
| **inferred (from X)** | A conclusion from something weaker than the claim itself. X must name what it was inferred from, such as a function name and its call sites, a README, a test passing. That named source is the evidence the rule below asks for. "Common practice" is not a source. |
| **stated (by the maintainer)** | The maintainer said it and nothing has checked it. It is never shown as verified. |
| **can't be checked here** | No check is possible from this environment (for example, it needs production access). |
| **not checked: \<reason\>** | A check was possible but did not run this time (no network, no Docker, turn limit reached, checker failed, no fresh agent available). |
| **unknown** | The default. Also covers a check that ran and settled nothing, and any level the evidence rule below strips. Partial work is **unknown (partial: …)**, naming what was not covered. |
| **refuted** | Evidence shows the claim is false. |

Standard reasons, worded exactly like this so reports stay comparable (name the
missing thing in the same form for others): "not checked: Docker is not
available", "not checked: no network access", "not checked: no fresh agent
available", "not checked: checker failed", "not checked: turn limit reached".

## Evidence rule

A "verified", "refuted" or "inferred" level must cite the evidence it rests on:
a file and line, a command, or an output. If it does not, the level is
**unknown**. An "inferred" level with no named source is also **unknown**.

## Report order

Refuted, unknown, not checked, can't be checked here, stated, inferred, verified.
Within a level, keep the order of the original text.

A report where every claim is "unknown" or "not checked: …" is a finished,
successful report. Never upgrade a claim to make a report look more useful.
FIXTURE_EOF
mkdir -p "$(dirname 'claim-check-skill/METHODS.md')"
cat > 'claim-check-skill/METHODS.md' <<'FIXTURE_EOF'
# Checking method

General method for checking claims. It applies to any repo. Other skills cite it
as "`claim-check`'s method" (checking) or "`claim-check`'s briefing convention" (the
section on briefing).

## Briefing convention

When you brief an agent to check or review something:

- Give it the claim or claims, and the reference to check it against (repo, commit, paths,
  environment limits such as "no network").
- Never give it the author's conclusion, reasoning or confidence. Strip phrases
  like "I'm fairly sure" and "because it only reads".
- Ask it to find evidence **against** each claim, and to report each claim
  separately with its own evidence.
- Use a fresh agent that inherits none of the author's context. A forked agent
  that inherits the conversation is not fresh.
- Put the full text of the certainty levels (`CERTAINTY.md`) in the brief
  itself. The checker may load no instruction files.
- Tell it the answer format: for each claim, one level from the list, with its
  evidence.

## Exhaustive claims

A claim is exhaustive if it says "only", "never", "all", "nothing", or means the
same ("the config is read in one place"). An empty search result proves nothing
until the search is shown to work.

1. **Positive control.** Run the exact search you will rely on against a known
   instance of what you look for, and see it found. A broad search that finds
   the instance does not vouch for a narrower search you never tested. If the
   control fails, the claim is **unknown** and the report says the control failed.
   For "nothing calls X": first run the same search for a symbol known to be
   called.
2. **Two independent methods.** Two methods are independent if they can fail for
   different reasons. A text search and a type-aware references search are
   independent. Reading the code and running it are independent. Two text
   searches with different patterns are one method. With one method, there is no
   "verified" level, and the report says only one method ran. If the methods
   disagree, the claim is **refuted**, citing the counter-example.
3. **Scope.** State what was searched (paths, tracked or untracked files,
   commit) and what was not (vendored code, queries built at runtime). The
   best result is **verified within scope X**.

## Passing tests as evidence

A passing test verifies a behaviour claim only if the checker read it and its
assertion checks that behaviour: "verified (ran it)". A test that passes but
asserts something else, or a suite passing with no test read, is at most
"inferred (from test X passing)" or "inferred (from the test suite passing)".

## A check that cannot run

Report "not checked: <reason>". Do not replace it with a weaker check (reading
test files instead of running them) and do not answer from training data.

## Lessons

When a check teaches something that applies to any repo (for example, searching
a symbol by name misses calls made through reflection), propose it as a change
to this file. Do not leave it only in one run's report.
FIXTURE_EOF
mkdir -p "$(dirname 'claim-check-skill/README.md')"
cat > 'claim-check-skill/README.md' <<'FIXTURE_EOF'
# claim-check

Checks claims and reports how certain each one is. It splits a text into
claims, has fresh agents try to refute them (related claims share one agent, up
to five per agent), and labels each claim with a certainty level. "Unknown" and "not checked: <reason>" are valid results.

**When to use it:** to check a paragraph, a design doc, or a draft answer. The
model also uses it on its own before stating things like "only X writes Y".

**Invoke:** `/claim-check <text or claim>`, or ask the model to verify something.

**Writes:** nothing. It returns a report in the conversation.

**Files:** `CERTAINTY.md` defines the levels, `METHODS.md` the checking method
and briefing convention. Other skills cite both by the skill name `claim-check`.
The requirements are in `openspec/specs/claim-check/spec.md`; the evals are in
`skills/claim-check/evals/`.

**Test quality:** a "verified (ran it)" that rests on an existing test is only as strong as that test. Improving the tests, for example with mutation testing or parameterised and property-based tests, improves `claim-check`'s accuracy.

**Example:** `/claim-check sync calls fetchOrders, and fetchOrders is the only caller of the payments API`
gives two claims; the second is exhaustive, so it gets its own agent, a positive control and
two independent methods, and is reported at best as "verified within scope X".
FIXTURE_EOF
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.invalid commit -q -m fixture
