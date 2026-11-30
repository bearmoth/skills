# requirements

## Purpose

Requirements for the `requirements` skill. The skill writes and checks
requirements in the format chosen in ADR-0001: one EARS sentence per
requirement, OpenSpec-style GIVEN/WHEN/THEN scenarios under it, and a status
and source on every requirement. Two systems are named below. "The requirements
skill" is an agent following the skill's instructions. "The lint" is the
skill's deterministic checking script. Statuses follow the decision log of
2026-11-27 (`docs/streams/decision-log.md`). A proposed requirement is a
recommendation that the maintainer has not yet accepted.

## Requirements

### Requirement: Requirement sentence follows an EARS pattern

The requirements skill SHALL write each requirement as one sentence that follows one of the five EARS patterns, with its clauses in the order EARS gives.

**Status**: decided · **Source**: R2, ADR-0001

#### Scenario: Behaviour triggered by an event

- **GIVEN** a behaviour that happens only after the maintainer asks for a review
- **WHEN** the requirements skill writes it as a requirement
- **THEN** the sentence uses the event-driven pattern, "When <trigger>, the <system> … <response>"
- **AND** the trigger comes before the response, not after it

#### Scenario: Unwanted behaviour

- **GIVEN** a behaviour that guards against a failure, such as a check that cannot run
- **WHEN** the requirements skill writes it as a requirement
- **THEN** the sentence uses the unwanted-behaviour pattern, "If <condition>, then the <system> … <response>"

#### Scenario: A user story is not a requirement sentence

- **GIVEN** the conversation phrases a need as "As a maintainer, I want …"
- **WHEN** the requirements skill writes the requirement
- **THEN** the sentence is rewritten into an EARS pattern
- **AND** the user-story phrasing does not appear as the requirement sentence

### Requirement: Every requirement has a scenario

The requirements skill SHALL put at least one GIVEN/WHEN/THEN scenario under each requirement sentence.

**Status**: decided · **Source**: R2, ADR-0001

#### Scenario: A requirement with no obvious edge case

- **GIVEN** a requirement whose behaviour has no obvious edge case
- **WHEN** the requirements skill writes it
- **THEN** it still has a scenario giving one specific case of the behaviour

### Requirement: Scenarios give cases, not restatements

The requirements skill SHALL write each scenario as a specific case or edge case of its requirement, never as a restatement of the requirement sentence.

**Status**: proposed · **Source**: R4 (ADR-0001, rule 1)

#### Scenario: A scenario that only restates

- **GIVEN** a requirement "If the lint finds no scenario under a requirement, then the lint … reject the requirement"
- **WHEN** the requirements skill drafts a scenario "GIVEN a requirement with no scenario, WHEN the lint runs, THEN it is rejected"
- **THEN** the skill replaces it with a specific case, such as a scenario header with an empty body
- **AND** the restating scenario does not remain in the spec

### Requirement: Failure scenarios name the wrong outcome

When a requirement guards against a false-confidence failure, the requirements skill SHALL give it a scenario that names the wrong outcome explicitly, as an AND-not line.

**Status**: proposed · **Source**: S1 handover (Inputs, "copy that style"); P1

#### Scenario: Exhaustive claim with a failed positive control

- **GIVEN** a requirement that a claim about everything is never reported as verified when its positive control fails
- **WHEN** the requirements skill writes its scenarios
- **THEN** one scenario ends with a line of the form "AND not 'verified: no writers found'"

### Requirement: One response per requirement

The requirements skill SHALL write exactly one normative keyword, and so one response, in each requirement sentence.

**Status**: proposed · **Source**: R4 (ADR-0001, rule 2)

#### Scenario: Two responses in one sentence

- **GIVEN** a behaviour where the lint both exits non-zero and names the failed check
- **WHEN** the requirements skill writes it
- **THEN** it becomes two requirements, each with one response
- **AND** not one sentence joining both responses with "and"

### Requirement: Normative keyword in capitals

The requirements skill SHALL write the normative keyword of each requirement in capital letters.

**Status**: proposed · **Source**: R4 (ADR-0001, rule 3); OpenSpec's keyword match is case-sensitive (`src/core/parsers/requirement-text.ts`, read at `f1cd852`)

#### Scenario: Lowercase keyword from EARS examples

- **GIVEN** an EARS example written with "shall" in lowercase
- **WHEN** the requirements skill adapts it into a requirement
- **THEN** the keyword is written in capitals
- **AND** not left in lowercase, which OpenSpec's validator does not detect

### Requirement: Every requirement has a status and a source

The requirements skill SHALL give each requirement a status of decided or proposed, and a source.

**Status**: decided · **Source**: R5

#### Scenario: A requirement inferred by the agent

- **GIVEN** a requirement the agent inferred, which nobody stated in the conversation
- **WHEN** the requirements skill writes it
- **THEN** its status is proposed
- **AND** its source says it was inferred and from what

### Requirement: Status and source metadata line

The requirements skill SHALL write the status and source as one line of the form `**Status**: <status> · **Source**: <source>`.

**Status**: proposed · **Source**: R6, R4 (ADR-0001, rule 4)

#### Scenario: Metadata line beside the requirement sentence

- **GIVEN** a requirement with a sentence and a metadata line
- **WHEN** OpenSpec's validator reads the requirement's text
- **THEN** it skips the metadata line and reads the sentence, because other text remains (read at `f1cd852`)

### Requirement: Spec file location

The requirements skill SHALL write a skill's requirements to `openspec/specs/<skill-name>/spec.md`.

**Status**: proposed · **Source**: R10; confirmed by reading OpenSpec at `f1cd852f4edce22b8df9548a4df889172ca8ff25` (`src/utils/item-discovery.ts`, `src/utils/spec-discovery.ts`, `src/core/root-selection.ts`)

#### Scenario: Requirements for the verify skill

- **GIVEN** the skill being specified is `verify`
- **WHEN** the requirements skill writes its requirements
- **THEN** they go to `openspec/specs/verify/spec.md`

#### Scenario: Not at the root of the specs folder

- **GIVEN** OpenSpec ignores a `spec.md` placed directly in `openspec/specs/`
- **WHEN** the requirements skill chooses where to write
- **THEN** it never writes `openspec/specs/spec.md`

### Requirement: Nothing becomes decided without the maintainer

If the maintainer has not explicitly accepted a requirement, then the requirements skill SHALL keep its status proposed.

**Status**: decided · **Source**: R7, P1

#### Scenario: A reviewer recommends accepting

- **GIVEN** a proposed requirement that the fresh reviewer recommends accepting
- **WHEN** the requirements skill records the review
- **THEN** the requirement's status stays proposed
- **AND** not decided

#### Scenario: Carried from a decision log

- **GIVEN** a decision log entry with status proposed
- **WHEN** the requirements skill drafts a requirement from it
- **THEN** the requirement's status is proposed, even if the agent has since confirmed the facts behind it

#### Scenario: An unclear reply

- **GIVEN** the maintainer replies to a round without clearly accepting or rejecting an item
- **WHEN** the requirements skill updates the spec
- **THEN** that item stays proposed and is asked again in the next round

### Requirement: Fresh review of the draft

When a draft spec is complete, the requirements skill SHALL have a fresh agent review it, given only the draft and its references and never the author's reasoning.

**Status**: decided · **Source**: R7

#### Scenario: The reviewer's brief

- **GIVEN** the author believes one requirement is weak
- **WHEN** the requirements skill briefs the reviewer
- **THEN** the brief names the spec file, its references and what to look for
- **AND** does not mention which requirement the author doubts

### Requirement: Review that could not run

If a fresh reviewer cannot be started, then the requirements skill SHALL tell the maintainer that the review did not happen.

**Status**: proposed · **Source**: inferred from P1 and R7

#### Scenario: No way to start a subagent

- **GIVEN** a runtime with no way to start a fresh agent
- **WHEN** the requirements skill reaches the review step
- **THEN** it reports that no fresh review ran
- **AND** does not review the draft itself and present that as the fresh review

### Requirement: Approval in rounds

When the fresh review is done, the requirements skill SHALL present the proposed requirements to the maintainer in rounds until none are proposed.

**Status**: decided · **Source**: R7

#### Scenario: The maintainer rejects an item

- **GIVEN** the maintainer rejects a proposed requirement in a round
- **WHEN** the next round is prepared
- **THEN** that requirement has been dropped or reworded, and a reworded one is proposed again

### Requirement: Round items are numbered recommendations

When the requirements skill presents a round, it SHALL number each item, give a recommendation for it, and word it so that "yes" accepts the recommendation.

**Status**: proposed · **Source**: S1 handover, step 4

#### Scenario: Recommending a drop

- **GIVEN** the skill recommends dropping a proposed requirement
- **WHEN** it presents that item
- **THEN** the item is worded so that "yes" drops the requirement

### Requirement: Changes as deltas

When an existing requirement changes, the requirements skill SHALL write the change as an ADDED, MODIFIED or REMOVED delta.

**Status**: proposed · **Source**: R11

#### Scenario: Changing a decided requirement

- **GIVEN** a decided requirement whose wording changes
- **WHEN** the requirements skill writes the change
- **THEN** it is a MODIFIED delta, and the modified requirement is proposed until the maintainer accepts it

### Requirement: Lint EARS check

If a requirement sentence follows none of the five EARS patterns, or has its clauses out of order, then the lint SHALL reject the requirement.

**Status**: decided · **Source**: R8

#### Scenario: Response before trigger

- **GIVEN** a sentence of the form "The <system> … <response> when <trigger>"
- **WHEN** the lint runs
- **THEN** it rejects the requirement for clause order
- **AND** does not accept it as event-driven

#### Scenario: Well-formed state-driven sentence

- **GIVEN** a sentence "While <state>, the <system> … <response>" with one keyword in capitals
- **WHEN** the lint runs
- **THEN** the EARS check passes

### Requirement: Lint single-keyword check

If a requirement sentence does not contain the normative keyword, in capitals, exactly once, then the lint SHALL reject the requirement.

**Status**: decided · **Source**: R8

#### Scenario: Keyword twice

- **GIVEN** a sentence with two responses, each with its own keyword
- **WHEN** the lint runs
- **THEN** it rejects the requirement

#### Scenario: Keyword only in lowercase

- **GIVEN** a sentence whose only keyword is "shall" in lowercase
- **WHEN** the lint runs
- **THEN** it rejects the requirement, because the capitalised keyword appears zero times
- **AND** does not accept the lowercase form

#### Scenario: Another normative keyword in its place

- **GIVEN** a sentence that uses "must", in capitals, as its only keyword
- **WHEN** the lint runs
- **THEN** it rejects the requirement, even though OpenSpec's validator would accept it

### Requirement: Lint status check

If a requirement has no status line whose status reads decided or proposed, then the lint SHALL reject the requirement.

**Status**: decided · **Source**: R8

#### Scenario: Status from another vocabulary

- **GIVEN** a requirement whose status line reads "accepted"
- **WHEN** the lint runs
- **THEN** it rejects the requirement
- **AND** does not treat "accepted" as decided

### Requirement: Lint scenario check

If a requirement has no scenario, then the lint SHALL reject the requirement.

**Status**: decided · **Source**: R8

#### Scenario: Scenario header with an empty body

- **GIVEN** a requirement whose only scenario is a header with nothing under it
- **WHEN** the lint runs
- **THEN** it rejects the requirement, as OpenSpec's validator does (read at `f1cd852`)

### Requirement: Lint failure report

When any requirement fails a check, the lint SHALL exit non-zero and name each failing requirement with the check it failed.

**Status**: proposed · **Source**: S1b goal, condition (2); R8

#### Scenario: Two failures in one file

- **GIVEN** a file where one requirement has no scenario and another has no status line
- **WHEN** the lint runs
- **THEN** its output names both requirements, each with its failed check
- **AND** does not stop after reporting the first

### Requirement: Lint rejects one bad example per check

The lint SHALL reject each of four bad examples, where each example fails exactly one of the four checks.

**Status**: proposed · **Source**: S1 handover, S1a step 1; S1b goal, condition (2)

#### Scenario: A check that has stopped working

- **GIVEN** a version of the lint whose scenario check has been removed
- **WHEN** the bad examples are run through it
- **THEN** the run fails, because the example with no scenario is accepted
- **AND** the run does not report that the lint is working

### Requirement: Lint accepts a good example

The lint SHALL accept a good example that passes all four checks.

**Status**: proposed · **Source**: inferred: rejecting bad examples alone cannot tell a working lint from one that rejects everything

#### Scenario: A lint that rejects everything

- **GIVEN** a version of the lint that exits non-zero on every input
- **WHEN** the good example is run through it
- **THEN** the run fails
- **AND** the lint is not reported as working, even though it rejected every bad example

### Requirement: Lint has no dependencies

The lint SHALL run with only POSIX sh or the Python standard library.

**Status**: proposed · **Source**: R13

#### Scenario: A fresh machine

- **GIVEN** a machine with Python 3 and no extra packages installed
- **WHEN** the lint runs
- **THEN** it completes its checks without installing anything

### Requirement: Files OpenSpec accepts

The requirements skill SHALL write spec files in OpenSpec's format, so that `openspec validate` can read them without changes.

**Status**: decided · **Source**: R3, ADR-0001

#### Scenario: Sections OpenSpec expects

- **GIVEN** a new spec file
- **WHEN** the requirements skill writes it
- **THEN** it has a `## Purpose` section and a `## Requirements` section, with each requirement under a `### Requirement:` header and each scenario under a `#### Scenario:` header

### Requirement: openspec validate is optional

The requirements skill SHALL treat `openspec validate` as an optional extra check, never as a required one.

**Status**: decided · **Source**: R8, R3

#### Scenario: OpenSpec not installed

- **GIVEN** a machine where `openspec` is not installed
- **WHEN** the requirements skill checks a spec
- **THEN** it runs the lint and reports that `openspec validate` was not run
- **AND** not that `openspec validate` passed
