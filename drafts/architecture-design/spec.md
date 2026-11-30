# architecture-design Specification

## Purpose

`architecture-design` runs the design conversation for a new system or a change
to an existing one, level by level along the C4 levels. It starts from
`system-map`'s current-state map, or from an empty map for a new system, and
keeps a living design doc that records what has been settled and what is still
proposed. Nothing becomes settled without the maintainer.

## Requirements

### Requirement: Runs the design conversation
The `architecture-design` skill SHALL run a design conversation with the maintainer for either a new system or a change to an existing one.
**Status**: decided · **Source**: A1

#### Scenario: A change to an existing system
- GIVEN the maintainer asks to design "move billing into its own service"
- WHEN `architecture-design` runs
- THEN it holds a design conversation about that change with the maintainer
- AND it does not produce a finished design without asking anything

### Requirement: Starts a change from system-map's map
When the design is a change to an existing system, the `architecture-design` skill SHALL start from the current-state map produced by `system-map`.
**Status**: proposed · **Source**: A4, S2d handover

#### Scenario: Existing repo
- GIVEN the maintainer asks to design a change in an existing repo
- WHEN `architecture-design` starts
- THEN it uses `system-map` to produce the current-state map first
- AND that map keeps its certainty levels

### Requirement: A new system starts from an empty map
When the design is for a new system, the `architecture-design` skill SHALL run the same conversation starting from an empty map.
**Status**: proposed · **Source**: A3

#### Scenario: Greenfield
- GIVEN the maintainer asks to design a system that doesn't exist yet
- WHEN `architecture-design` starts
- THEN the map starts empty and gains elements only as they are decided
- AND no element is tagged "verified", because there is nothing yet to check

### Requirement: No design question before the map is confirmed
While the maintainer has not confirmed the current-state map, the `architecture-design` skill SHALL NOT ask a design question.
**Status**: proposed · **Source**: A4

#### Scenario: Maintainer jumps ahead
- GIVEN `system-map` has shown the current-state map and asked for confirmation
- WHEN the maintainer replies with a design idea instead of confirming
- THEN `architecture-design` asks for the map to be confirmed or corrected first
- AND it does not ask the first design question yet

### Requirement: Questions go top-down
The `architecture-design` skill SHALL settle questions at a higher C4 level before asking questions at a lower level, unless the maintainer asks about a lower level.
**Status**: decided · **Source**: A2

#### Scenario: Containers before components
- GIVEN the question "does billing get its own database?" is still open
- WHEN `architecture-design` picks its next question
- THEN it does not ask about the components inside the billing service

#### Scenario: The maintainer asks to go deeper
- GIVEN container-level questions are still open
- WHEN the maintainer asks how the billing service's retry logic should work
- THEN `architecture-design` answers at the component level for that branch

### Requirement: Questions are labeled with level and branch
When `architecture-design` asks a design question, the `architecture-design` skill SHALL label it with its C4 level and the branch of the map it belongs to.
**Status**: proposed · **Source**: A5

#### Scenario: A labeled question
- GIVEN the conversation is at the container level, on the billing branch
- WHEN `architecture-design` asks whether billing needs its own database
- THEN the question is labeled with "container" and "billing"

### Requirement: Living design doc
The `architecture-design` skill SHALL keep a living design doc that is updated each time a decision is settled.
**Status**: proposed · **Source**: A5

#### Scenario: A decision is settled
- GIVEN the maintainer accepts "billing gets its own database"
- WHEN the conversation moves on
- THEN the design doc already records that decision

### Requirement: One Mermaid C4 diagram per level
The `architecture-design` skill SHALL include in the design doc a Mermaid C4 diagram for each C4 level the design has reached.
**Status**: proposed · **Source**: A5

#### Scenario: Two levels reached
- GIVEN the design has settled context-level and container-level decisions
- WHEN the design doc is updated
- THEN it contains a Mermaid C4 context diagram and a Mermaid C4 container diagram
- AND it has no component diagram yet

### Requirement: Settled and proposed are visibly different
The `architecture-design` skill SHALL mark every element in the design doc and its diagrams as either settled or proposed.
**Status**: proposed · **Source**: derived from P1 and A5 (S2a)

#### Scenario: An option under discussion
- GIVEN "add a message queue between API and billing" has been suggested but not accepted
- WHEN the design doc is updated
- THEN the queue appears marked as proposed
- AND it is not drawn the same way as settled elements

### Requirement: Nothing is settled without the maintainer
The `architecture-design` skill SHALL NOT mark a design decision as settled unless the maintainer has explicitly accepted it.
**Status**: proposed · **Source**: derived from P1 and R7 (S2a)

#### Scenario: Silence is not acceptance
- GIVEN `architecture-design` recommended an option
- WHEN the maintainer replies about something else without accepting it
- THEN the option stays proposed

### Requirement: Options name their design pattern
When `architecture-design` offers design options, the `architecture-design` skill SHALL name the design pattern each option uses and its trade-offs.
**Status**: proposed · **Source**: A6

#### Scenario: Two integration options
- GIVEN the question "how does billing learn about new orders?"
- WHEN `architecture-design` offers options
- THEN one option is named as a pattern such as "event-driven, publish/subscribe" and another as "synchronous request/response"
- AND each option lists its trade-offs

#### Scenario: No pattern fits
- GIVEN an option that doesn't correspond to any known pattern
- WHEN `architecture-design` offers it
- THEN it says the option follows no named pattern
- AND it does not attach a pattern name that doesn't fit

### Requirement: Options come with a recommendation
When `architecture-design` offers design options, the `architecture-design` skill SHALL say which option it recommends and why.
**Status**: proposed · **Source**: A6

#### Scenario: Recommendation with an unknown
- GIVEN the best option depends on traffic volumes that are "unknown"
- WHEN `architecture-design` recommends an option
- THEN the recommendation says it depends on that unknown
- AND it does not present the traffic volumes as known

### Requirement: Reuses the maintainer's verified skills by name
The `architecture-design` skill SHALL use `grilling`, `domain-modeling` and `codebase-design` by skill name for questioning, domain terms and module design.
**Status**: proposed · **Source**: U1, P2, P4

#### Scenario: Pinning down a term
- GIVEN the conversation uses "account" in two different senses
- WHEN `architecture-design` needs the term pinned down
- THEN it uses `domain-modeling` by skill name
- AND it does not refer to a file path inside that skill

### Requirement: No team-owned skills
The `architecture-design` skill SHALL NOT use skills owned by a team outside this repo.
**Status**: decided · **Source**: P2

#### Scenario: A team skill is installed
- GIVEN a team-owned design-review skill is installed alongside `architecture-design`
- WHEN `architecture-design` runs
- THEN it does not invoke that skill
