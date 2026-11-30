---
status: accepted
date: 2026-11-30
---

# Write requirements as EARS sentences, checked by our own lint

Inside OpenSpec's spec files ([ADR-0001](0001-use-openspec-cli.md)), each
requirement's sentence follows an EARS pattern. A deterministic lint of our own
checks that it does.

## Why our own lint

OpenSpec's `config.yaml` has `rules` and `context` fields, but they are injected
into prompts, not enforced. Its validator checks OpenSpec's structure, not EARS.
So EARS conformance would only be advice unless something we own fails the
build.

## Not decided here

- **Combining rules** (proposed, not decided):
  1. The EARS sentence states the general condition. Scenarios give specific
     cases and edge cases, never a restatement of the requirement.
  2. One response (one SHALL) per requirement, even though EARS allows several.
  3. SHALL in capitals. OpenSpec's validator matches `SHALL|MUST`
     case-sensitively (see Facts), so lower case would fail `validate`.
- **Whether a requirement carries a status, a source, both, or neither.** Open,
  defaulting to YAGNI. The lint's checks depend on the answer.
- **What exactly the lint checks.** Candidates found so far, none decided: a
  lint that finds zero requirements must fail; it must fail on a crash, on
  SHALL NOT, and on a SHALL inside code.
- **A scenario rule against vacuous passes** (for example, "can't double book"
  passes if every booking fails). Open.

## Facts this relies on

About OpenSpec at commit `f1cd852` (package 2.2.0), read from its source.
Nothing was installed or run. Check them again before relying on them.

| Fact | Certainty |
|---|---|
| `rules` and `context` in `config.yaml` are injected into prompts and not enforced | verified (read it) |
| `validate` requires at least one scenario per requirement | verified (read it) |
| `validate` matches SHALL/MUST case-sensitively (`src/core/parsers/requirement-text.ts`) | verified (read it) |
| `archive` keeps any extra lines in a requirement block, because it merges the blocks as raw text | inferred (read the code, not run) |
