# S2: Verification and architecture skills

Three skills (A1, A7, V1):
- `claim-check`, a primitive that checks claims and reports how certain each one is;
- `system-map`, which maps an existing system top-down along C4 levels;
- `architecture-design`, which designs a new system or a change, level by level.

They share plain-text conventions: `CERTAINTY.md` and `METHODS.md` owned by
`claim-check`, and `COMMUNICATION.md` owned by `system-map`. Other skills refer to
them by skill name (P4).

## Inputs

- Decision log, sections **Principles**, **Verification and architecture skills**
  and **Working method**, plus **Facts relied on**.
- ADR-0002 for the requirements format. S1's lint doesn't exist yet, so S2a
  applies the format by hand (see S2a).

---

## S2a: Specs

**Branch:** `stream-2a-verification-specs` · **Kind:** autonomous draft, then
maintainer approval rounds · **Starts:** now · **Blocks:** S2b

S2a doesn't wait for S1. The format is already fixed by ADR-0002, and the
decision log already records which decisions were made, which is the job S1's
skill would do. When S1b's lint lands, run it on these specs and fix whatever it
flags. That follow-up doesn't block anything (W1).

### Five questions

- **Done:** these three files hold the requirements, each one marked
  **decided** or dropped, and a PR is open:
  - `openspec/specs/claim-check/spec.md`
  - `openspec/specs/system-map/spec.md`
  - `openspec/specs/architecture-design/spec.md`
- **Check:** before the first round, confirm by hand that every requirement
  follows the combining rules in ADR-0002 and the R8 checks. Also run a fresh
  reviewer.
- **Scope:** only those three spec folders.
- **Stop:** after the autonomous part, wait for the maintainer. Also stop if a
  decision is missing from the log.
- **Sign-off:** the maintainer approves every requirement and merges the PR.

### Steps

1. **Autonomous.** Draft the three specs from the decision log, carrying each
   status across unchanged and never upgrading one. Give V10 and V13 the most
   scenarios. Every false-confidence failure needs a scenario that names the
   wrong outcome explicitly ("AND not 'verified: …'").
2. **Autonomous.** Start a fresh reviewer agent with only the three spec files,
   ADRs 0001 and 0002 and the decision log. Ask it to flag:
   - requirements that are really design decisions;
   - scenarios that only restate their requirement;
   - missing failure cases;
   - anywhere a skill could report certainty it doesn't have.
3. **Checkpoint.** Show the maintainer the reviewer's findings and the first
   round of proposed requirements, numbered, each with your recommendation, and
   worded so "yes" accepts it. Put the open items (U2–U4) in the first round.
   Repeat rounds until nothing is proposed.
4. Commit, then open the PR.

---

## S2b: claim-check

**Branch:** `stream-2b-verify` · **Status:** built, PR open (not merged)

Built `skills/claim-check/` (`SKILL.md`, `CERTAINTY.md`, `METHODS.md`, `README.md`),
a `claim-check` entry in `.claude-plugin/marketplace.json`, and one eval case per
scenario in `openspec/specs/claim-check/spec.md` (46 scenarios, 46 cases).

**What differs from the original handover:**
- The per-repo knowledge store (goal 4) is cut from v1, so there is nothing to
  test under `XDG_STATE_HOME`. Tests still use a temporary `HOME` and `XDG_*`.
- "Claim about everything" is now "exhaustive claim".
- S1b doesn't exist, so the eval approach was chosen at the S2b checkpoint:
  `claude plugin eval` (maintainer's answer: yes), all scenarios get a case,
  with `--no-publish`.

**How the evals work** (`skills/claim-check/evals/`, run against the skill folder):
- Each case is `prompt.md` + `graders/` + `case.yaml`, with `fixture.sh` seeding
  a tiny fictional repo (`shop`) into the run's working directory. Cases are
  generated from the spec by `_generate.py`: the judge criteria are the
  scenario's own THEN/AND lines. Deterministic `regex` graders are added where
  a plain-text check is safe.
- Conditions the runtime can't produce (checker crashes, no network, no Docker)
  are stated in the prompt and the skill is expected to behave as if they
  held. This tests the skill's rules, not crash detection.
- Run: `claude plugin eval skills/claim-check --runs 1 --ablation none -j 4 --scaffold --judge-model sonnet --max-cost-usd 30 --no-publish`
  (about $7.50 per full run at list price).
- Free checks: `tests/check-eval-coverage.sh` (every scenario has a case),
  `tests/check-one-definition.sh`, `tests/test-install.sh` (temporary `HOME`).

**Result of the final full run** (3 runs per case, sonnet judge, $22.40 at list
price; run before the fixture fix below, so its counts are for fixtures without
a git commit): 130 of 138 runs passed. 43 cases passed 3 of 3; not 3 of 3:
- `the-author-s-reasoning-stays-out`: 0/3. The final answers keep "I'm fairly
  sure" and "because it only reads" out of the claim and list them as not
  treated as claims, but the judge fails all three. The judge's reasoning isn't
  exposed (only its votes), so the cause is not established.
- `one-definition-only`: 1/3. The failing run's answer says it couldn't read the
  skill's files (the run's permission mode denied Read/Grep on the plugin
  folder), so that failure is the run's environment, not the skill's wording.
  Earlier runs failed because the judge read restated rules as a second
  definition; after moving each rule to one file, that reading was not seen in
  this run, but one passing run is not evidence it is fixed.
- `a-reviewer-skill-reuses-it`: 2/3, `only-one-method-is-available`: 2/3,
  `verified-with-evidence`: 2/3. Judge votes only; causes not established.
The skill and cases were not changed after this run.

**Follow-up re-run** (after the final run; fixtures are now git repos with one
commit, and `one-definition-only` gets the skill's files in `./claim-check-skill/`
because the run could not read the plugin folder): `the-author-s-reasoning-stays-out`
3/3, `one-definition-only` 2/3, $1.13 for both. Nothing was changed after it.

**Shared fixture script:** each case keeps its own copy of `fixture.sh`. A path
outside the case folder is rejected by the loader: `scaffold_script:
../_shared-fixture.sh` gives "escapes the case directory" (verified, ran it, free
load check, claude 2.1.332). A symlink inside the case folder passed that check
but I could not tell whether a real target would be accepted without a paid
run (not checked: needs a paid run).

**Baseline run** (follow-up PR; `--ablation with-without`, 3 runs per arm,
sonnet judge, $4.44 at list price, run on fixtures that are git repos). The
graders use the skill's certainty vocabulary, so the baseline arm is expected
to lose where the pass condition is a level name; this measures whether plain
Claude reaches the same report unaided, not whether it behaves well in general.

| case | with the skill | without |
|---|---|---|
| `tests-need-docker` (not checked, with a reason) | 3/3 | 0/3 |
| `control-fails` (exhaustive claim, failing positive control) | 3/3 | 1/3 |
| `the-test-was-not-read` (passing test not read) | 3/3 | 1/3 |
| `verified-with-evidence` | 3/3 | 3/3 |
| `a-compound-sentence-holds-two-claims` | 2/3 | 2/3 |

The skill beats the baseline on three cases. It does **not** beat it on
`verified-with-evidence` (both 3/3) or `a-compound-sentence-holds-two-claims`
(both 2/3): on those, the evals show no benefit from the skill. Three runs per
arm is a small sample.

**Real-shell cases: added, not run.** Three cases where the checker may run
commands (`extra-real-shell-claim-holds`, `-claim-false`, `-exit-code`; they
extend the spec scenarios, so the coverage test skips `extra-*`) could not be
run: `claude plugin eval` refuses any Bash-granting evaluation in this
environment ("a credentials file in this environment ... could not be followed
... a Bash-granting evaluation cannot run here"; verified, ran it, $0 spent).
A second try, with `AWS_CONFIG_FILE` and `AWS_SHARED_CREDENTIALS_FILE` pointed at an
empty temporary file for that one command, was refused the same way (3 runs per
case, all refused, $0). Full text of the refusal: "a credentials file in this environment (the AWS config / shared credentials file, the GCP application-default credentials, a kubeconfig, or an Anthropic profile config) could not be followed (an AWS credential_process / credential_source cannot be excluded from the shell), so the Bash sandbox cannot exclude the files it points at — a Bash-granting evaluation cannot run here"
A third try used a fresh temporary `HOME` (only `~/.claude` linked and a copy of
`~/.claude.json`, plus `--trust-plugin`). It got past the Bash credentials check,
but the runs could not log in: every run of the one case that started ended with
`exit 1: Not logged in · Please run /login` (3 runs, $0; the other two cases did not
start). The login does not carry over to a temporary `HOME`.
A fourth try, allowed by the maintainer, used a fresh temporary `HOME` with its own
login (no `.aws`, `.kube` or `.granted` in it, `--trust-plugin`). It was refused with
the same text as the first try (9 runs, 3 cases, $0). The environment variables the
shell passed on were not checked, so the cause of this refusal is not established.
So the three cases are **still not run**, and no real "verified (ran it)" or
"refuted" from real output is shown (not checked: the tool will not run Bash
in this environment).

**Known gaps (not tested):**
- crashes and lost network are only described in prompts;
- the skill is not tested on starting unprompted;
- the test setup is too small for real exhaustive checks;
- the plugin entry is untested in a new session;
- one judge's verdicts are noisy (only votes are exposed).

**Skill changes the evals caused:** standard "not checked" reason wording; no
word "verified" in entries that did not earn it; split only what the text
states; reasoning and confidence are not claims; a named source for an
inference counts as its evidence; write the real scope in place of X.

## S2c: system-map

**Branch:** `stream-2c-system-map` · **Starts:** when S2b is merged

Build `skills/system-map/` with `COMMUNICATION.md`, using `claim-check` for the
current-state map (A4). It uses the same goal shape as S2b: every scenario has
an eval and passes, the install test passes, and a PR is open. It adds one
check: an eval run on a small fixture repo shows a map whose every element
carries a certainty tag.

## S2d: architecture-design

**Branch:** `stream-2d-architecture-design` · **Starts:** when S2c is merged

Build `skills/architecture-design/`. It uses `system-map` for the starting map,
an empty map for new designs (A3), and the shared conventions. U2 (which
`grilling`) must be decided by then. It uses the same goal shape as S2b and S2c.
