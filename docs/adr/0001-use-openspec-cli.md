---
status: accepted
date: 2026-11-30
---

# Use OpenSpec's CLI and file structure

Specs in this repo use OpenSpec's CLI and its file structure: `openspec/specs/`,
change folders under `openspec/changes/`, `openspec validate`, and
`openspec archive` to merge a change's deltas into the main specs.

How requirement sentences are worded and checked is a separate decision:
[ADR-0002](0002-ears-requirements-with-lint.md).

This ADR was rewritten on 2026-11-30. The earlier version rejected the CLI and
kept only its file format. That choice was made without the option below
("use the CLI, add our own layer") ever being put to the maintainer, and it
rested on a fact that turned out to be partly wrong. The history is in git.

## Considered options

- **OpenSpec's file format only, no CLI, our own archive step.** Rejected. It
  rebuilds change folders and archiving ourselves: a home-made convention
  competing with an established one, which we would then have to support.
- **Use the CLI and structure, with our own layer on top.** Chosen. What the
  layer contains is in ADR-0002.

## Not decided here

- **How requirements are drafted.** Either our own drafting skill on top of the
  CLI, or OpenSpec's `/opsx:propose` with config rules and our lint on top.
  Open.
- **Installing OpenSpec.** Nothing has been installed. Installing it needs the
  maintainer's explicit OK.

## Consequences

- We depend on an external CLI, so its version is pinned.
- `openspec init --tools none` is used, so OpenSpec installs no AI skills or
  commands of its own.
- Telemetry is opted out.
- Tests that run `init` use a temporary `HOME` and `XDG_*`, never the real home
  directory.
- OpenSpec's expanded profile has a `/opsx:verify` command, whose name clashes
  with our `verify` skill. `init --tools none` doesn't install it. The clash is
  settled: the skill was renamed `claim-check`.

## Facts this relies on

About OpenSpec at commit `f1cd852` (package 2.2.0), read from its source.
Nothing was installed or run. Check them again before relying on them.

| Fact | Certainty |
|---|---|
| A version can be pinned with `OPENSPEC_VERSION=vX.Y.Z` for the install script, `openspec install [version]`, or npm `@fission-ai/openspec@X.Y.Z` | verified (read it) |
| `openspec init --tools none` writes no AI skills or commands, but still creates `openspec/specs`, `openspec/changes`, `openspec/changes/archive` and `openspec/config.yaml` | verified (read it) |
| `init` also records the project in OpenSpec's global data folder | verified (read it) |
| Telemetry is on unless opted out (`OPENSPEC_TELEMETRY=0`, `DO_NOT_TRACK=1`, or `openspec config set telemetry.enabled false`) | verified (read it) |
| `validate --strict` fails on warnings as well as errors | verified (read it) |
| `/opsx:propose` asks when an ambiguity would materially affect scope, behaviour, compatibility or acceptance criteria, and records "a reasonable assumption" for minor details (`src/core/templates/workflows/propose.ts`) | verified (read it) |
| The expanded profile has `/opsx:verify` ("validate implementation against artifacts") | verified (read it) |
