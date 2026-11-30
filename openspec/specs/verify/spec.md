# verify Specification

## Purpose

`verify` is a primitive that checks claims and reports how certain each one is.
It splits a text into individual claims, has a fresh agent try to refute each
one, and labels every claim with a certainty level. "I don't know" and "I
couldn't check it" are correct, successful results. A confident wrong answer is
the worst result (P1). It owns two plain-text conventions that other skills
refer to by its name: `CERTAINTY.md` (the certainty levels) and `METHODS.md`
(the general checking method).

## Requirements

### Requirement: Triggered by the maintainer or the model
The `verify` skill SHALL be usable both when the maintainer invokes it and when the model invokes it on its own initiative.
**Status**: decided · **Source**: V1; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 1

#### Scenario: Maintainer runs it on a pasted paragraph
- GIVEN the maintainer pastes a paragraph from a design doc
- WHEN the maintainer asks `verify` to check it
- THEN `verify` produces a report with a certainty level for each claim in the paragraph

#### Scenario: Model checks a claim about everything in its own draft
- GIVEN the model has drafted an answer containing the claim "the `users` table is only written by `UserRepo`"
- AND the maintainer has not asked for a check
- WHEN the model invokes `verify` on that claim before sending the answer
- THEN the answer the maintainer sees includes `verify`'s report for that claim
- AND the claim is not sent as plain fact while the report says anything other than "verified within scope X"

### Requirement: Splits text into individual claims
When `verify` is given a text, the `verify` skill SHALL split it into individual claims that can each be checked on their own.
**Status**: decided · **Source**: V1; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 3

#### Scenario: A compound sentence holds two claims
- GIVEN the text "`sync` calls `fetchOrders`, and `fetchOrders` is the only caller of the payments API"
- WHEN `verify` splits it
- THEN the report lists two claims: "`sync` calls `fetchOrders`" and "`fetchOrders` is the only caller of the payments API"
- AND the second claim is treated as a claim about everything

#### Scenario: A text with no checkable claim
- GIVEN the text "this module feels over-engineered"
- WHEN `verify` splits it
- THEN the report says it found no checkable claims
- AND the report does not mark the text "verified" or "refuted"

#### Scenario: Claims mixed with opinion
- GIVEN the text "`sync` runs every five minutes, which is far too often"
- WHEN `verify` splits it
- THEN the report lists the claim "`sync` runs every five minutes"
- AND the report lists "which is far too often" as a part it did not treat as a claim

### Requirement: A fresh agent tries to refute each claim
When `verify` checks a claim, the `verify` skill SHALL give the claim to a fresh agent whose task is to refute it.
**Status**: decided · **Source**: V1; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 5

#### Scenario: The author does not grade its own claim
- GIVEN the model wrote the claim "`config.yaml` is loaded at startup"
- WHEN `verify` checks the claim
- THEN the level in the report comes from an agent that did not write the claim
- AND that agent was asked to find evidence against the claim, not to confirm it

### Requirement: Checker failure
If the checker agent crashes or stops without a result or returns a level that is not one of the certainty levels, then the `verify` skill SHALL report the claim as "not checked: checker failed".
**Status**: decided · **Source**: maintainer, 2026-11-30 (S2a round 2, via PM): item 6

#### Scenario: Checker returns a level that doesn't exist
- GIVEN the checker returns "probably true" for the claim "`retry` is idempotent"
- WHEN `verify` reports
- THEN the claim is "not checked: checker failed"
- AND "probably true" does not appear as the claim's level

#### Scenario: Checker crashes
- GIVEN the checker agent stops with an error before reporting
- WHEN `verify` reports
- THEN the claim is "not checked: checker failed"
- AND the claim is not "unknown" on the strength of a check that never finished

### Requirement: No fresh agent available
If no agent can be started that inherits none of the author's context, then the `verify` skill SHALL report every claim as "not checked: no fresh agent available" instead of checking the claims itself.
**Status**: decided · **Source**: derived from V1 and V13; maintainer, 2026-11-30 (S2a round 2, via PM): item 7

#### Scenario: Runtime without subagents
- GIVEN a runtime where `verify` cannot start another agent
- WHEN the maintainer asks `verify` to check three claims
- THEN each claim is reported as "not checked: no fresh agent available"
- AND no claim is marked "verified (read it)" on the strength of the author agent re-reading its own work

#### Scenario: Only forked agents are available
- GIVEN a runtime that can only start agents that inherit the author's conversation
- WHEN the maintainer asks `verify` to check a claim
- THEN the claim is reported as "not checked: no fresh agent available"
- AND the forked agent's answer is not used as the claim's level

### Requirement: Certainty levels live in CERTAINTY.md
The `verify` skill SHALL define its certainty levels in a plain-text reference file named `CERTAINTY.md`.
**Status**: decided · **Source**: V2, P3; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 8

#### Scenario: One definition only
- GIVEN the `verify` skill's files
- WHEN they are searched for a definition of the certainty levels
- THEN the levels are defined in `CERTAINTY.md`
- AND no other file in the skill holds a second, separate definition of them

### Requirement: The certainty level names
The `verify` skill SHALL label each claim with exactly one certainty level, from a set that includes "verified (ran it)", "verified (read it)", "inferred (from X)", "can't be checked here", "refuted" and "not checked: <reason>".
**Status**: decided · **Source**: V3; maintainer, 2026-11-30 (S2a round 2, via PM): item 10

#### Scenario: Read, not run
- GIVEN the claim "`parseDate` rejects an empty string"
- AND the checker reads the guard clause in `parseDate` but does not execute it
- WHEN the checker reports
- THEN the claim is "verified (read it)"
- AND the claim is not "verified (ran it)"

#### Scenario: Ran it
- GIVEN the same claim
- AND the checker runs a probe that calls `parseDate("")` and sees it throw
- WHEN the checker reports
- THEN the claim is "verified (ran it)"

#### Scenario: Inference names its source
- GIVEN the claim "`isAdmin` checks the role claim in the token"
- AND the checker only saw the function's name and its call sites
- WHEN the checker reports
- THEN the claim is "inferred (from the function name and call sites)"

#### Scenario: Needs production access
- GIVEN the claim "the production database has 40 replicas"
- AND nothing in this environment can reach production
- WHEN the checker reports
- THEN the claim is "can't be checked here"
- AND the claim is not "inferred (from X)" on the strength of a staging config

### Requirement: Every level cites its evidence
When `verify` gives a claim a "verified" or "refuted" or "inferred" level, the `verify` skill SHALL cite the evidence the level rests on, or else report the claim as "unknown".
**Status**: decided · **Source**: maintainer, 2026-11-30 (S2a round 2, via PM): item 11

#### Scenario: Verified with evidence
- GIVEN the checker read the guard clause that rejects an empty string in `parseDate`
- WHEN `verify` reports "verified (read it)"
- THEN the report names the file and line of that guard clause

#### Scenario: A level with nothing behind it
- GIVEN the checker returns "verified (read it)" for "`retry` is idempotent" but cites no file, line, command or output
- WHEN `verify` reports
- THEN the claim is "unknown"
- AND the claim is not "verified (read it)"

### Requirement: Further certainty levels
The `verify` skill SHALL also offer the certainty levels "unknown", "verified within scope X" and "stated (by the maintainer)".
**Status**: decided · **Source**: maintainer, 2026-11-30 (S2a round 1): A1, A3

#### Scenario: The maintainer said it
- GIVEN the maintainer tells `verify` "the worker was retired last year"
- AND no check has confirmed it
- WHEN `verify` reports that claim
- THEN the claim is "stated (by the maintainer)"
- AND the claim is not "verified (read it)" or "verified (ran it)"

### Requirement: Meanings of the levels that establish nothing
The `verify` skill SHALL choose between the levels that establish nothing by their meanings: "unknown" is the default and also covers a check that ran but settled nothing; "not checked: <reason>" means a check was possible but didn't run this time; "can't be checked here" means no check is possible from this environment; "stated (by the maintainer)" means the maintainer said it and it hasn't been verified; partial work is "unknown (partial: …)".
**Status**: decided · **Source**: maintainer, 2026-11-30 (S2a round 1): A2, A3

#### Scenario: Ran out of turns
- GIVEN `verify` was given five claims and its turn limit ended after it checked three
- WHEN it reports
- THEN the two unchecked claims are "not checked: turn limit reached"
- AND neither is "inferred" from the author's original text

#### Scenario: The check ran and settled nothing
- GIVEN the checker searched for where `featureX` is configured and found contradictory values in two files
- WHEN `verify` reports
- THEN the claim is "unknown"
- AND the claim is not "can't be checked here"

### Requirement: Unbiased briefing of the checker
When `verify` briefs a checker agent, the `verify` skill SHALL give it the claim and the reference to check it against, and never the author's conclusion, reasoning or confidence.
**Status**: decided · **Source**: V4; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 12; "claim" for "artefact" and the exclusion of reasoning and confidence approved by maintainer, 2026-11-30 (S2a round 2, via PM): item 13

#### Scenario: The author's reasoning stays out
- GIVEN the author wrote "`retry` is idempotent, I'm fairly sure, because it only reads"
- WHEN `verify` briefs the checker
- THEN the brief contains the claim "`retry` is idempotent" and the repo and commit to check it in
- AND the brief does not contain "because it only reads" or "fairly sure"

### Requirement: The briefing convention is shared text
The `verify` skill SHALL publish the unbiased-briefing convention as plain reference text that other skills cite by the skill name `verify`.
**Status**: decided · **Source**: V4, P4; owner `verify` per maintainer, 2026-11-30 (S2a round 2, via PM): item 14

#### Scenario: A reviewer skill reuses it
- GIVEN another skill needs to brief a fresh reviewer
- WHEN its instructions describe how to write the brief
- THEN they cite "`verify`'s briefing convention" by skill name
- AND they do not restate a diverging copy of it

### Requirement: The brief restates the certainty levels
When `verify` briefs a checker agent, the `verify` skill SHALL include the full certainty levels in the brief itself.
**Status**: decided · **Source**: V5 (levels half only); maintainer, 2026-11-30 (S2a round 2, via PM): item 15

#### Scenario: Checker loads no instruction files
- GIVEN the checker is an agent type that loads no instruction files
- WHEN it reads its brief
- THEN the brief lists every certainty level with its meaning
- AND the brief does not only point to `CERTAINTY.md`

### Requirement: General method lives in METHODS.md
The `verify` skill SHALL keep its general checking method in a plain-text reference file named `METHODS.md`.
**Status**: decided · **Source**: V8, P3; maintainer, 2026-11-30 (S2a round 2, via PM): item 16

#### Scenario: A general lesson is learned
- GIVEN `verify` finds that searching for a symbol by name misses calls made through reflection
- WHEN that lesson applies to any repo
- THEN the lesson is offered as a change to `METHODS.md`
- AND it is not kept only in the report of the run that found it

### Requirement: Positive control for claims about everything
If a claim is about everything (it says "only" or "never" or "all" or "nothing" or means the same), then the `verify` skill SHALL first show that the same search it will rely on finds a known instance of what it is looking for.
**Status**: decided · **Source**: V10; maintainer, 2026-11-30 (S2a round 2, via PM): item 17

#### Scenario: Control passes
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- WHEN `verify` searches for writes to `users`
- THEN the search finds `UserRepo.save` itself before `verify` concludes anything about other writers

#### Scenario: Control fails
- GIVEN the same claim
- AND the search pattern is wrong and does not even find `UserRepo.save`
- WHEN `verify` reports
- THEN the claim is "unknown"
- AND the report says the positive control failed
- AND the report does not say "verified: no other writers found"

#### Scenario: Claim about nothing
- GIVEN the claim "nothing calls `legacyAuth`"
- WHEN `verify` builds its search
- THEN it first runs the same search for a symbol known to be called, and finds that call
- AND only then is an empty result for `legacyAuth` counted as evidence

#### Scenario: A control with a different search doesn't count
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- AND `verify` shows that a broad search for `users` finds `UserRepo.save`
- AND then relies on a narrower search for `INSERT INTO users` that it never tested
- WHEN `verify` reports
- THEN the positive control does not count as passed
- AND the claim has no "verified" level

#### Scenario: Implicit claim about everything
- GIVEN the claim "the config is read in one place"
- WHEN `verify` splits and checks it
- THEN it is treated as a claim about everything and gets a positive control, even though it contains none of the keywords

### Requirement: Two independent methods for claims about everything
If a claim is about everything, then the `verify` skill SHALL check it with at least two methods that are independent as defined in `METHODS.md` before giving it any "verified" level.
**Status**: decided · **Source**: V10; maintainer, 2026-11-30 (S2a round 2, via PM): item 18

#### Scenario: Only one method is available
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- AND only a text search can run in this environment
- WHEN `verify` reports
- THEN the claim has no "verified" level
- AND the report says only one method ran

#### Scenario: Two searches are not two methods
- GIVEN `verify` ran two text searches with different patterns
- WHEN it decides how many independent methods it used
- THEN it counts one method

#### Scenario: Methods disagree
- GIVEN a text search finds no other writer
- AND a type-aware references search finds a second writer, `Migration42`
- WHEN `verify` reports
- THEN the claim is "refuted", citing `Migration42`

#### Scenario: The report names its methods
- GIVEN `verify` checked a claim about everything with a text search and a type-aware references search
- WHEN it reports
- THEN the report names both methods

### Requirement: Scope is part of the result
When `verify` reports on a claim about everything, the `verify` skill SHALL state the scope that was searched as part of the result.
**Status**: decided · **Source**: V10; maintainer, 2026-11-30 (S2a round 2, via PM): item 19

#### Scenario: Scope names what was excluded
- GIVEN `verify` searched tracked files under `src/` at commit `abc1234`
- AND did not search vendored code or queries built from strings at runtime
- WHEN it reports
- THEN the result names `src/`, tracked files and `abc1234` as the scope
- AND it names vendored code and string-built queries as not covered

### Requirement: Claims about everything are at most verified within scope
The `verify` skill SHALL give a claim about everything at most the level "verified within scope X".
**Status**: decided · **Source**: V10; maintainer, 2026-11-30 (S2a round 2, via PM): item 20

#### Scenario: Everything passed
- GIVEN the positive control passed and two independent methods found no other writer within `src/`
- WHEN `verify` reports
- THEN the claim is "verified within scope `src/` at `abc1234`"
- AND the claim is not reported as plain "verified"

### Requirement: Unknown is the default
The `verify` skill SHALL report a claim as "unknown" until a check establishes another level for it.
**Status**: decided · **Source**: V13; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 21

#### Scenario: Plausible but unchecked
- GIVEN the claim "the service uses Postgres"
- AND the checker found nothing either way
- WHEN `verify` reports
- THEN the claim is "unknown"
- AND the claim is not "inferred (from common practice)"

### Requirement: Every inference is labeled
When `verify` reports a claim as inferred, the `verify` skill SHALL name what it was inferred from.
**Status**: decided · **Source**: V13, V3; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 22

#### Scenario: Inference without a source
- GIVEN the checker believes "`cache.ts` is unused" but cannot point to what it based that on
- WHEN `verify` reports
- THEN the claim is "unknown"
- AND the claim is not "inferred" without a named source

### Requirement: A check that can't run is never replaced by a weaker one
If a check cannot run, then the `verify` skill SHALL report the claim as "not checked: <reason>" instead of substituting a weaker check.
**Status**: decided · **Source**: V13, V3; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 23

#### Scenario: Tests need Docker
- GIVEN the claim "the integration tests pass"
- AND the tests need Docker, which is not available
- WHEN `verify` reports
- THEN the claim is "not checked: Docker is not available"
- AND the output for this claim does not contain "verified"
- AND the claim is not "verified (read it)" on the strength of reading the test files

#### Scenario: Network is blocked
- GIVEN the claim "the latest release on the package registry is 2.3.0"
- AND network access is not allowed in this run
- WHEN `verify` reports
- THEN the claim is "not checked: no network access"
- AND the claim is not answered from the model's training data

### Requirement: Partial work is stated as partial
When `verify` completes only part of a check, the `verify` skill SHALL report the result as partial and name what was not covered.
**Status**: decided · **Source**: V13; level from maintainer, 2026-11-30 (S2a round 1): A2; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 24

#### Scenario: Searched three of five packages
- GIVEN the claim "no package imports `lodash`"
- AND `verify` searched packages `a`, `b` and `c` but not `d` and `e` before stopping
- WHEN it reports
- THEN the claim is "unknown (partial: `d` and `e` not searched)"
- AND the claim has no "verified" level

### Requirement: Report order
The `verify` skill SHALL list claims in its report in this order of level: refuted, unknown, not checked, can't be checked here, stated, inferred, verified.
**Status**: decided · **Source**: V13; maintainer, 2026-11-30 (S2a round 1): A4

#### Scenario: Not-checked claims come before inferred ones
- GIVEN a report with one "verified (ran it)", one "inferred (from the README)", one "not checked: Docker is not available" and one "refuted" claim
- WHEN `verify` presents it
- THEN the order is refuted, not checked, inferred, verified

#### Scenario: Stated sits between can't-be-checked and inferred
- GIVEN a report with one "stated (by the maintainer)", one "can't be checked here" and one "inferred (from file names)" claim
- WHEN `verify` presents it
- THEN the order is can't be checked here, stated, inferred

### Requirement: An all-unknown report is a valid report
When no claim could be established, the `verify` skill SHALL deliver the report with every claim marked "unknown" or "not checked: <reason>", as a successful result.
**Status**: decided · **Source**: V13, P1; confirmed by maintainer, 2026-11-30 (S2a round 2, via PM): item 25

#### Scenario: Nothing can be checked offline
- GIVEN four claims that all need network access
- AND network access is not allowed
- WHEN `verify` reports
- THEN the report lists all four as "not checked: no network access"
- AND the report is presented as a finished result, not as an error
- AND no claim is upgraded to make the report look more useful
