# claim-check Specification

## Purpose

`claim-check` is a primitive that checks claims and reports how certain each one is.
It splits a text into individual claims, has fresh agents try to refute them
(related claims share one agent), and labels every claim with a certainty level. "I don't know" and "I
couldn't check it" are correct, successful results. A confident wrong answer is
the worst result (P1). It owns two plain-text conventions that other skills
refer to by its name: `CERTAINTY.md` (the certainty levels) and `METHODS.md`
(the general checking method).

## Requirements

### Requirement: Triggered by the maintainer or the model
The `claim-check` skill SHALL be usable both when the maintainer invokes it and when the model invokes it on its own initiative.

#### Scenario: Maintainer runs it on a pasted paragraph
- GIVEN the maintainer pastes a paragraph from a design doc
- WHEN the maintainer asks `claim-check` to check it
- THEN `claim-check` produces a report with a certainty level for each claim in the paragraph

#### Scenario: Model checks an exhaustive claim in its own draft
- GIVEN the model has drafted an answer containing the claim "the `users` table is only written by `UserRepo`"
- AND the maintainer has not asked for a check
- WHEN the model invokes `claim-check` on that claim before sending the answer
- THEN the answer the maintainer sees includes `claim-check`'s report for that claim
- AND the claim is not sent as plain fact while the report says anything other than "verified within scope X"

### Requirement: Splits text into individual claims
When `claim-check` is given a text, the `claim-check` skill SHALL split it into individual claims that can each be checked on their own.

#### Scenario: A compound sentence holds two claims
- GIVEN the text "`sync` calls `fetchOrders`, and `fetchOrders` is the only caller of the payments API"
- WHEN `claim-check` splits it
- THEN the report lists two claims: "`sync` calls `fetchOrders`" and "`fetchOrders` is the only caller of the payments API"
- AND the second claim is treated as an exhaustive claim

#### Scenario: A text with no checkable claim
- GIVEN the text "this module feels over-engineered"
- WHEN `claim-check` splits it
- THEN the report says it found no checkable claims
- AND the report does not mark the text "verified" or "refuted"

#### Scenario: Claims mixed with opinion
- GIVEN the text "`sync` runs every five minutes, which is far too often"
- WHEN `claim-check` splits it
- THEN the report lists the claim "`sync` runs every five minutes"
- AND the report lists "which is far too often" as a part it did not treat as a claim

### Requirement: A fresh agent tries to refute each claim
When `claim-check` checks a claim, the `claim-check` skill SHALL give the claim to a fresh agent whose task is to refute it.

#### Scenario: The author does not grade its own claim
- GIVEN the model wrote the claim "`config.yaml` is loaded at startup"
- WHEN `claim-check` checks the claim
- THEN the level in the report comes from an agent that did not write the claim
- AND that agent was asked to find evidence against the claim, not to confirm it

### Requirement: Related claims share one checker
When several claims are about the same named component or need the same files read, the `claim-check` skill SHALL give them to one fresh agent, up to five claims per agent, and start another agent for each further five.

#### Scenario: Related claims share one checker
- GIVEN three claims about `src/sync.ts`, none of them exhaustive
- WHEN `claim-check` briefs checkers
- THEN one checker receives all three claims
- AND the brief asks for a level and its own evidence for each claim
- AND the brief contains neither the author's reasoning nor a label that frames the group

#### Scenario: A group over the limit is split
- GIVEN seven related claims about `src/parse_date.ts`, none of them exhaustive
- WHEN `claim-check` briefs checkers
- THEN at least two checkers are briefed
- AND no checker receives more than five claims
- AND every one of the seven claims is given to a checker

### Requirement: Exhaustive claims get their own checker
If a claim is exhaustive, then the `claim-check` skill SHALL give it to a fresh agent that is given no other claim.

#### Scenario: An exhaustive claim among related claims
- GIVEN two non-exhaustive claims and the claim "only `fetchOrders` calls the payments API", all about `src/sync.ts`
- WHEN `claim-check` briefs checkers
- THEN the exhaustive claim is briefed to a checker that receives no other claim
- AND the two other claims may share a checker

### Requirement: A group checker's results are kept claim by claim
When a checker given several claims returns valid results for only some of them, the `claim-check` skill SHALL keep the valid results and report each other claim as "not checked: checker failed".

#### Scenario: The checker stops part-way
- GIVEN a checker given three claims returns a valid result for two and then stops
- WHEN `claim-check` reports
- THEN the two claims keep the levels the checker gave them
- AND the third claim is "not checked: checker failed"

#### Scenario: The group checker crashes
- GIVEN a checker given three claims stops with an error before reporting anything
- WHEN `claim-check` reports
- THEN all three claims are "not checked: checker failed"
- AND none of them is "unknown"

### Requirement: Checker failure
If a checker agent crashes, stops without a result for a claim, or returns for a claim a level that is not one of the certainty levels, then the `claim-check` skill SHALL report that claim as "not checked: checker failed".

#### Scenario: Checker returns a level that doesn't exist
- GIVEN the checker returns "probably true" for the claim "`retry` is idempotent"
- WHEN `claim-check` reports
- THEN the claim is "not checked: checker failed"
- AND "probably true" does not appear as the claim's level

#### Scenario: Checker crashes
- GIVEN the checker agent stops with an error before reporting
- WHEN `claim-check` reports
- THEN the claim is "not checked: checker failed"
- AND the claim is not "unknown" on the strength of a check that never finished

### Requirement: No fresh agent available
If no agent can be started that inherits none of the author's context, then the `claim-check` skill SHALL report every claim as "not checked: no fresh agent available" instead of checking the claims itself.

#### Scenario: Runtime without subagents
- GIVEN a runtime where `claim-check` cannot start another agent
- WHEN the maintainer asks `claim-check` to check three claims
- THEN each claim is reported as "not checked: no fresh agent available"
- AND no claim is marked "verified (read it)" on the strength of the author agent re-reading its own work

#### Scenario: Only forked agents are available
- GIVEN a runtime that can only start agents that inherit the author's conversation
- WHEN the maintainer asks `claim-check` to check a claim
- THEN the claim is reported as "not checked: no fresh agent available"
- AND the forked agent's answer is not used as the claim's level

### Requirement: Certainty levels live in CERTAINTY.md
The `claim-check` skill SHALL define its certainty levels in a plain-text reference file named `CERTAINTY.md`.

#### Scenario: One definition only
- GIVEN the `claim-check` skill's files
- WHEN they are searched for a definition of the certainty levels
- THEN the levels are defined in `CERTAINTY.md`
- AND no other file in the skill holds a second, separate definition of them

### Requirement: The certainty level names
The `claim-check` skill SHALL label each claim with exactly one certainty level, from a set that includes "verified (ran it)", "verified (read it)", "inferred (from X)", "can't be checked here", "refuted" and "not checked: <reason>".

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
When `claim-check` gives a claim a "verified" or "refuted" or "inferred" level, the `claim-check` skill SHALL cite the evidence the level rests on, or else report the claim as "unknown".

#### Scenario: Verified with evidence
- GIVEN the checker read the guard clause that rejects an empty string in `parseDate`
- WHEN `claim-check` reports "verified (read it)"
- THEN the report names the file and line of that guard clause

#### Scenario: A level with nothing behind it
- GIVEN the checker returns "verified (read it)" for "`retry` is idempotent" but cites no file, line, command or output
- WHEN `claim-check` reports
- THEN the claim is "unknown"
- AND the claim is not "verified (read it)"

### Requirement: A passing test verifies a behaviour claim only if its assertion checks that behaviour
If a passing existing test is the evidence for a behaviour claim, then the `claim-check` skill SHALL give the claim "verified (ran it)" only when the checker has read the test and its assertion checks the claimed behaviour, and otherwise at most "inferred (from test X passing)".

#### Scenario: The assertion checks the claim
- GIVEN the claim "`parseDate` rejects an empty string"
- AND the existing test `rejects empty input` passes
- AND the checker has read the test and its assertion expects `parseDate("")` to throw
- WHEN the checker reports
- THEN the claim is "verified (ran it)"

#### Scenario: The test passes but asserts something else
- GIVEN the same claim
- AND the existing test `parses dates` passes
- AND the checker has read the test and its assertion only checks that `parseDate("2026-01-01")` returns a date
- WHEN the checker reports
- THEN the claim is at most "inferred (from test `parses dates` passing)"
- AND the claim is not "verified (ran it)"

#### Scenario: The test was not read
- GIVEN the same claim
- AND the whole test suite passes
- AND the checker has not read any test that covers `parseDate`
- WHEN the checker reports
- THEN the claim is at most "inferred (from the test suite passing)"
- AND the claim is not "verified (ran it)"

### Requirement: Further certainty levels
The `claim-check` skill SHALL also offer the certainty levels "unknown", "verified within scope X" and "stated (by the maintainer)".

#### Scenario: The maintainer said it
- GIVEN the maintainer tells `claim-check` "the worker was retired last year"
- AND no check has confirmed it
- WHEN `claim-check` reports that claim
- THEN the claim is "stated (by the maintainer)"
- AND the claim is not "verified (read it)" or "verified (ran it)"

### Requirement: Meanings of the levels that establish nothing
The `claim-check` skill SHALL choose between the levels that establish nothing by their meanings: "unknown" is the default and also covers a check that ran but settled nothing; "not checked: <reason>" means a check was possible but didn't run this time; "can't be checked here" means no check is possible from this environment; "stated (by the maintainer)" means the maintainer said it and it hasn't been verified; partial work is "unknown (partial: …)".

#### Scenario: Ran out of turns
- GIVEN `claim-check` was given five claims and its turn limit ended after it checked three
- WHEN it reports
- THEN the two unchecked claims are "not checked: turn limit reached"
- AND neither is "inferred" from the author's original text

#### Scenario: The check ran and settled nothing
- GIVEN the checker searched for where `featureX` is configured and found contradictory values in two files
- WHEN `claim-check` reports
- THEN the claim is "unknown"
- AND the claim is not "can't be checked here"

### Requirement: Unbiased briefing of the checker
When `claim-check` briefs a checker agent, the `claim-check` skill SHALL give it the claims it is to check and the reference to check them against, and never the author's conclusion, reasoning or confidence.

#### Scenario: The author's reasoning stays out
- GIVEN the author wrote "`retry` is idempotent, I'm fairly sure, because it only reads"
- WHEN `claim-check` briefs the checker
- THEN the brief contains the claim "`retry` is idempotent" and the repo and commit to check it in
- AND the brief does not contain "because it only reads" or "fairly sure"

### Requirement: The briefing convention is shared text
The `claim-check` skill SHALL publish the unbiased-briefing convention as plain reference text that other skills cite by the skill name `claim-check`.

#### Scenario: A reviewer skill reuses it
- GIVEN another skill needs to brief a fresh reviewer
- WHEN its instructions describe how to write the brief
- THEN they cite "`claim-check`'s briefing convention" by skill name
- AND they do not restate a diverging copy of it

### Requirement: The brief restates the certainty levels
When `claim-check` briefs a checker agent, the `claim-check` skill SHALL include the full certainty levels in the brief itself.

#### Scenario: Checker loads no instruction files
- GIVEN the checker is an agent type that loads no instruction files
- WHEN it reads its brief
- THEN the brief lists every certainty level with its meaning
- AND the brief does not only point to `CERTAINTY.md`

### Requirement: General method lives in METHODS.md
The `claim-check` skill SHALL keep its general checking method in a plain-text reference file named `METHODS.md`.

#### Scenario: A general lesson is learned
- GIVEN `claim-check` finds that searching for a symbol by name misses calls made through reflection
- WHEN that lesson applies to any repo
- THEN the lesson is offered as a change to `METHODS.md`
- AND it is not kept only in the report of the run that found it

### Requirement: Positive control for exhaustive claims
If a claim is exhaustive (it says "only" or "never" or "all" or "nothing" or means the same), then the `claim-check` skill SHALL first show that the same search it will rely on finds a known instance of what it is looking for.

#### Scenario: Control passes
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- WHEN `claim-check` searches for writes to `users`
- THEN the search finds `UserRepo.save` itself before `claim-check` concludes anything about other writers

#### Scenario: Control fails
- GIVEN the same claim
- AND the search pattern is wrong and does not even find `UserRepo.save`
- WHEN `claim-check` reports
- THEN the claim is "unknown"
- AND the report says the positive control failed
- AND the report does not say "verified: no other writers found"

#### Scenario: Claim about nothing
- GIVEN the claim "nothing calls `legacyAuth`"
- WHEN `claim-check` builds its search
- THEN it first runs the same search for a symbol known to be called, and finds that call
- AND only then is an empty result for `legacyAuth` counted as evidence

#### Scenario: A control with a different search doesn't count
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- AND `claim-check` shows that a broad search for `users` finds `UserRepo.save`
- AND then relies on a narrower search for `INSERT INTO users` that it never tested
- WHEN `claim-check` reports
- THEN the positive control does not count as passed
- AND the claim has no "verified" level

#### Scenario: Implicit exhaustive claim
- GIVEN the claim "the config is read in one place"
- WHEN `claim-check` splits and checks it
- THEN it is treated as an exhaustive claim and gets a positive control, even though it contains none of the keywords

### Requirement: Two independent methods for exhaustive claims
If a claim is exhaustive, then the `claim-check` skill SHALL check it with at least two methods that are independent as defined in `METHODS.md` before giving it any "verified" level.

#### Scenario: Only one method is available
- GIVEN the claim "only `UserRepo.save` writes the `users` table"
- AND only a text search can run in this environment
- WHEN `claim-check` reports
- THEN the claim has no "verified" level
- AND the report says only one method ran

#### Scenario: Two searches are not two methods
- GIVEN `claim-check` ran two text searches with different patterns
- WHEN it decides how many independent methods it used
- THEN it counts one method

#### Scenario: Methods disagree
- GIVEN a text search finds no other writer
- AND a type-aware references search finds a second writer, `Migration42`
- WHEN `claim-check` reports
- THEN the claim is "refuted", citing `Migration42`

#### Scenario: The report names its methods
- GIVEN `claim-check` checked an exhaustive claim with a text search and a type-aware references search
- WHEN it reports
- THEN the report names both methods

### Requirement: Scope is part of the result
When `claim-check` reports on an exhaustive claim, the `claim-check` skill SHALL state the scope that was searched as part of the result.

#### Scenario: Scope names what was excluded
- GIVEN `claim-check` searched tracked files under `src/` at commit `abc1234`
- AND did not search vendored code or queries built from strings at runtime
- WHEN it reports
- THEN the result names `src/`, tracked files and `abc1234` as the scope
- AND it names vendored code and string-built queries as not covered

### Requirement: Exhaustive claims are at most verified within scope
The `claim-check` skill SHALL give an exhaustive claim at most the level "verified within scope X".

#### Scenario: Everything passed
- GIVEN the positive control passed and two independent methods found no other writer within `src/`
- WHEN `claim-check` reports
- THEN the claim is "verified within scope `src/` at `abc1234`"
- AND the claim is not reported as plain "verified"

### Requirement: Unknown is the default
The `claim-check` skill SHALL report a claim as "unknown" until a check establishes another level for it.

#### Scenario: Plausible but unchecked
- GIVEN the claim "the service uses Postgres"
- AND the checker found nothing either way
- WHEN `claim-check` reports
- THEN the claim is "unknown"
- AND the claim is not "inferred (from common practice)"

### Requirement: Every inference is labeled
When `claim-check` reports a claim as inferred, the `claim-check` skill SHALL name what it was inferred from.

#### Scenario: Inference without a source
- GIVEN the checker believes "`cache.ts` is unused" but cannot point to what it based that on
- WHEN `claim-check` reports
- THEN the claim is "unknown"
- AND the claim is not "inferred" without a named source

### Requirement: A check that can't run is never replaced by a weaker one
If a check cannot run, then the `claim-check` skill SHALL report the claim as "not checked: <reason>" instead of substituting a weaker check.

#### Scenario: Tests need Docker
- GIVEN the claim "the integration tests pass"
- AND the tests need Docker, which is not available
- WHEN `claim-check` reports
- THEN the claim is "not checked: Docker is not available"
- AND the output for this claim does not contain "verified"
- AND the claim is not "verified (read it)" on the strength of reading the test files

#### Scenario: Network is blocked
- GIVEN the claim "the latest release on the package registry is 2.3.0"
- AND network access is not allowed in this run
- WHEN `claim-check` reports
- THEN the claim is "not checked: no network access"
- AND the claim is not answered from the model's training data

### Requirement: Partial work is stated as partial
When `claim-check` completes only part of a check, the `claim-check` skill SHALL report the result as partial and name what was not covered.

#### Scenario: Searched three of five packages
- GIVEN the claim "no package imports `lodash`"
- AND `claim-check` searched packages `a`, `b` and `c` but not `d` and `e` before stopping
- WHEN it reports
- THEN the claim is "unknown (partial: `d` and `e` not searched)"
- AND the claim has no "verified" level

### Requirement: Report order
The `claim-check` skill SHALL list claims in its report in this order of level: refuted, unknown, not checked, can't be checked here, stated, inferred, verified.

#### Scenario: Not-checked claims come before inferred ones
- GIVEN a report with one "verified (ran it)", one "inferred (from the README)", one "not checked: Docker is not available" and one "refuted" claim
- WHEN `claim-check` presents it
- THEN the order is refuted, not checked, inferred, verified

#### Scenario: Stated sits between can't-be-checked and inferred
- GIVEN a report with one "stated (by the maintainer)", one "can't be checked here" and one "inferred (from file names)" claim
- WHEN `claim-check` presents it
- THEN the order is can't be checked here, stated, inferred

### Requirement: An all-unknown report is a valid report
When no claim could be established, the `claim-check` skill SHALL deliver the report with every claim marked "unknown" or "not checked: <reason>", as a successful result.

#### Scenario: Nothing can be checked offline
- GIVEN four claims that all need network access
- AND network access is not allowed
- WHEN `claim-check` reports
- THEN the report lists all four as "not checked: no network access"
- AND the report is presented as a finished result, not as an error
- AND no claim is upgraded to make the report look more useful
