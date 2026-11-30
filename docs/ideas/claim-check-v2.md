# claim-check: ideas for later

Ideas only. Nothing here is decided, planned or scheduled. Don't build from this file. Starting any of it needs the maintainer, via a new OpenSpec change.

## Per-repo memory store

A per-repository notes file, kept outside the repository, where `claim-check` would record what it learned about a repository and where the truth for each kind of claim lives.

Deferred: not needed for v1, per the maintainer, 2026-11-30.

### Draft text (draft, never approved)

#### Per-repo knowledge location
The `claim-check` skill SHALL store per-repo knowledge at `${XDG_STATE_HOME:-~/.local/state}/claim-check/<repo-key>.md`, unless an environment variable overrides that location.

##### Scenario: XDG_STATE_HOME is unset
- GIVEN `XDG_STATE_HOME` is unset and the override variable is unset
- WHEN `claim-check` records a per-repo entry
- THEN the entry is written under `~/.local/state/claim-check/`

##### Scenario: XDG_STATE_HOME is set
- GIVEN `XDG_STATE_HOME` is `/tmp/state` and the override variable is unset
- WHEN `claim-check` records a per-repo entry
- THEN the entry is written under `/tmp/state/claim-check/`

##### Scenario: The override wins
- GIVEN `XDG_STATE_HOME` is `/tmp/state` and the override variable points to `/tmp/other`
- WHEN `claim-check` records a per-repo entry
- THEN the entry is written under `/tmp/other`
- AND nothing is written under `/tmp/state/claim-check/`

#### Repo key
The `claim-check` skill SHALL key per-repo knowledge by the normalized `origin` URL, or by the hash of the first commit when the repo has no `origin`.

##### Scenario: Two worktrees share one file
- GIVEN two worktrees of the same repo with the same `origin`
- WHEN `claim-check` runs in each
- THEN both read and write the same per-repo file

##### Scenario: No origin
- GIVEN a repo with commits but no `origin` remote
- WHEN `claim-check` records a per-repo entry
- THEN the file name is derived from the hash of the repo's first commit

#### No repo key available
If a repo has neither an `origin` nor any commit, then the `claim-check` skill SHALL report "per-repo knowledge: not available (no origin, no commits)" instead of writing a per-repo entry.

##### Scenario: Freshly initialized repo
- GIVEN a directory where `git init` ran and nothing was committed
- WHEN `claim-check` checks a claim there
- THEN the report says per-repo knowledge is not available
- AND no file is created in the state folder

#### Per-repo knowledge stays out of the project
The `claim-check` skill SHALL NOT write per-repo knowledge anywhere inside the repository being checked.

##### Scenario: Clean tree after a run
- GIVEN a repo with a clean working tree
- WHEN `claim-check` checks claims and records per-repo entries
- THEN `git status` in the repo still shows a clean working tree

##### Scenario: Survives worktree removal
- GIVEN `claim-check` recorded entries while running in a worktree
- WHEN that worktree is removed and `claim-check` runs in another worktree of the same repo
- THEN the earlier entries are still available

#### Shape of a per-repo entry
The `claim-check` skill SHALL record each per-repo entry as a claim with its certainty level, the date it was checked and the commit it was checked at.

##### Scenario: Entry fields
- GIVEN `claim-check` established "tests run with `just test`" as "verified (ran it)" at commit `abc1234` on 2026-11-27
- WHEN it records the entry
- THEN the entry contains the claim, "verified (ran it)", 2026-11-27 and `abc1234`

#### Old entries are re-checked before use
When `claim-check` is about to rely on a per-repo entry checked at a different commit from the current one, the `claim-check` skill SHALL re-check the entry first.

##### Scenario: The entry predates HEAD
- GIVEN an entry "tests run with `just test`", "verified (ran it)" at commit `abc1234`
- AND the current commit is `def5678`
- WHEN a check depends on that entry
- THEN `claim-check` re-checks it at `def5678` before using it
- AND the report does not cite the entry as "verified (ran it)" on the strength of the `abc1234` result alone

##### Scenario: The re-check fails
- GIVEN the same old entry
- AND re-running it at `def5678` fails because `just` is no longer configured
- WHEN `claim-check` reports
- THEN the entry is updated to the new result at `def5678`
- AND claims that depended on it are not marked "verified"

#### Per-repo file maps where the truth is
The `claim-check` skill SHALL organize each per-repo file by kind of claim (structure, behavior, runtime/config, history/intent, external, can't be checked here), recording where the truth for that kind lives in this repo.

##### Scenario: Runtime truth is outside the repo
- GIVEN a repo whose deployed configuration comes from a separate infrastructure repo
- WHEN `claim-check` records what it learned
- THEN the "runtime/config" section says the truth is in the infrastructure repo, not in the defaults in this repo

#### Blind spots are recorded
When a check reveals a blind spot in a repo, the `claim-check` skill SHALL record it in that repo's per-repo file.

##### Scenario: Generated code is not tracked
- GIVEN a search for callers misses code that is generated at build time and not in git
- WHEN `claim-check` discovers this
- THEN the per-repo file records that generated code is not visible to searches of tracked files

#### Searches start from known blind spots
When `claim-check` starts a search in a repo, the `claim-check` skill SHALL start from the blind spots already recorded for that repo.

##### Scenario: A known blind spot shapes the next search
- GIVEN the per-repo file records that generated code is not tracked
- WHEN `claim-check` checks "nothing calls `legacyAuth`"
- THEN the search covers generated code, or the reported scope says generated code was not searched

## Result cache

Reusing earlier check results instead of re-running checks, keyed so that stale results are not served.

Deferred: not needed for v1, per the maintainer, 2026-11-30.

### Draft text (draft, never approved)

#### Cache for behavior checks
When `claim-check` runs a behavior check through the repo's task runner, the `claim-check` skill SHALL use the task runner's own cache.

##### Scenario: Task runner already ran the tests
- GIVEN the repo's task runner has a cached test result for the current inputs
- WHEN `claim-check` checks "the unit tests pass" through the task runner
- THEN it uses the task runner's result rather than keeping a separate cache of its own

#### Cache key for other checks
The `claim-check` skill SHALL key cached results of checks that don't go through a task runner by the full commit and the lockfile.

##### Scenario: Lockfile changed, commit did not
- GIVEN a cached result for commit `abc1234`
- AND the lockfile has changed since that result was cached
- WHEN `claim-check` checks the same claim
- THEN the cached result is not reused

#### Uncommitted changes bypass the cache
If the working tree has uncommitted changes, then the `claim-check` skill SHALL NOT reuse a cached result keyed by commit.

##### Scenario: Dirty tree
- GIVEN a cached result for commit `abc1234`
- AND the working tree has an uncommitted edit to a file the claim is about
- WHEN `claim-check` checks the claim
- THEN it runs the check again instead of reusing the cached result

#### Runtime and config claims are not served stale
The `claim-check` skill SHALL NOT reuse a cached result for a runtime or config claim beyond a short time limit.

##### Scenario: Yesterday's runtime check
- GIVEN a cached result from yesterday for "the staging service has feature flag `X` on"
- WHEN `claim-check` checks the same claim today
- THEN it checks again or reports "not checked: <reason>"
- AND it does not report yesterday's result as current

## Saved probes

Keeping useful probe scripts between runs and re-running their positive control before trusting them again.

Deferred: not needed for v1, per the maintainer, 2026-11-30.

### Draft text (draft, never approved)

#### Saved probe scripts
When a probe script proves useful, the `claim-check` skill SHALL save it in the state folder rather than in the repository being checked.

##### Scenario: Probe is kept for next time
- GIVEN `claim-check` wrote a script that checks which config file the app loads
- WHEN the script produced a result `claim-check` relied on
- THEN the script is saved under the state folder for this repo
- AND `git status` in the repo shows no new file

#### Saved probes re-run their positive control
When `claim-check` reuses a saved probe, the `claim-check` skill SHALL re-run the probe's positive control before using its result.

##### Scenario: Control no longer passes
- GIVEN a saved probe whose positive control looked for the function `loadConfig`
- AND `loadConfig` has since been renamed
- WHEN `claim-check` reuses the probe
- THEN the control fails and the probe's result is not used
- AND the claim is "unknown", not "verified (ran it)"

#### Probes become tests only by the maintainer's decision
The `claim-check` skill SHALL NOT add a probe to the repository as a test unless the maintainer decides to.

##### Scenario: Offering is allowed, adding is not
- GIVEN a saved probe that would make a good regression test
- WHEN `claim-check` finishes
- THEN it may offer to turn the probe into a test
- AND no test file is added to the repo without the maintainer's answer

## Filing issues about itself

`claim-check` offering to file an issue against its own repository when it finds a weakness in its own method.

Deferred: not needed for v1, per the maintainer, 2026-11-30.

### Draft text (draft, never approved)

#### Offers to file an issue about its own method
When `claim-check` finds a weakness in its own method, the `claim-check` skill SHALL offer to file an issue on the repo that holds `claim-check`.

##### Scenario: A verified claim turns out false
- GIVEN `claim-check` marked "only `UserRepo.save` writes `users`" as verified within scope
- AND a later check finds another writer inside that scope
- WHEN `claim-check` reports the refutation
- THEN it offers to file an issue describing how the earlier check missed the writer
- AND the offered issue targets the repo that holds `claim-check`, not the repo being checked

#### Never files an issue by itself
The `claim-check` skill SHALL NOT file an issue without the maintainer's explicit approval.

##### Scenario: No answer to the offer
- GIVEN `claim-check` offered to file an issue
- WHEN the maintainer does not answer, or moves on to something else
- THEN no issue is filed

#### No dependency on other issue-filing skills
The `claim-check` skill SHALL NOT copy or depend on another issue-filing skill.

##### Scenario: Another issue skill is installed
- GIVEN an issue-filing skill from another source is installed
- WHEN `claim-check` offers to file an issue
- THEN its own instructions describe the offer and the issue
- AND it does not invoke or include the other skill

## Showing a test can fail

Before counting a passing test as evidence for a behaviour claim, the checker would also show that the test fails when the claimed behaviour is broken, which is mutation testing.

Deferred: not for v1, per the maintainer, 2026-11-30 (PR #3 review).

The maintainer's concern behind it: reading a test's assertion, as v1 requires, doesn't guard against wrong test logic, an inverted assertion or other logical errors in the test. A test that can't fail proves nothing.

It relates to the open scenario rule against vacuous passes in ADR-0002.

The note for the usage docs (a "verified (ran it)" that rests on a test is only as strong as that test) moved to `skills/claim-check/README.md`.

### Draft text (draft, never approved)

#### A passing test must be shown to fail when the behaviour is broken
When `claim-check` relies on a passing existing test for a behaviour claim, the `claim-check` skill SHALL show that the test fails when the claimed behaviour is broken before giving the claim "verified (ran it)".

##### Scenario: The test cannot fail
- GIVEN the claim "`parseDate` rejects an empty string"
- AND the test `rejects empty input` passes
- AND the test still passes after `parseDate` is changed to accept an empty string
- WHEN the checker reports
- THEN the claim is not "verified (ran it)"

## Is "the tests pass" an exhaustive claim?

An open question, not an idea for a change yet. Nothing is decided.

"The integration tests pass" means *all* of them pass, so it can be read as an exhaustive claim ("all"). v1 doesn't say whether it is one.

Where it came up: in one of three re-runs of the eval case `tests-need-docker` after the rename (PR #6), `claim-check` treated the claim as exhaustive. Its level was still right ("not checked: Docker is not available"), but it added a note that a passing run would give at most "verified within scope X". That tripped the case's check that the report must not contain "verified".

The two answers lead different ways:

- **It is exhaustive.** The skill's note was correct, and the case's check is too strict: it should ban "verified" as the claim's level, not the word anywhere in the report.
- **It isn't.** The skill should be told not to read a test-suite claim as exhaustive, and the case stays as it is.

Deciding it needs the maintainer, via a new OpenSpec change.
