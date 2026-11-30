# system-map Specification

## Purpose

`system-map` maps an existing system top-down along the C4 levels: the
high-level picture first, going deeper only where that's useful or when asked.
Every element of the map carries a certainty level from `verify`, so the
maintainer can see what was checked and what was guessed. It works on its own
and is also the starting point for `architecture-design`. It owns the plain-text
top-down communication convention, `COMMUNICATION.md`, which other skills refer
to by its name.

## Requirements

### Requirement: Works standalone
The `system-map` skill SHALL map an existing system without needing `architecture-design` or a design question.
**Status**: decided · **Source**: A1

#### Scenario: Mapping with no design goal
- GIVEN the maintainer asks "map this repo for me" and mentions no change
- WHEN `system-map` runs
- THEN it produces the map
- AND it does not start asking design questions

### Requirement: Starts at the top C4 level
When `system-map` presents a map, the `system-map` skill SHALL present the highest C4 level before any lower level.
**Status**: decided · **Source**: A2

#### Scenario: First view of a monorepo
- GIVEN a monorepo with a web app, an API, a worker and a database
- WHEN `system-map` first presents the map
- THEN it shows the system, its users and the external systems it talks to
- AND it does not open with a list of files or classes

### Requirement: Goes deeper only where useful or asked
When the maintainer asks to go deeper on one element, the `system-map` skill SHALL expand only that element to the next C4 level.
**Status**: decided · **Source**: A2

#### Scenario: Zooming into one container
- GIVEN the map shows the containers web app, API, worker and database
- WHEN the maintainer asks to go deeper on the API
- THEN the map shows the API's components
- AND the web app, worker and database stay at the container level

### Requirement: Every map element carries a certainty level
The `system-map` skill SHALL tag every element and relationship in the map with a certainty level from `verify`'s `CERTAINTY.md`.
**Status**: proposed · **Source**: A4, V2, P4

#### Scenario: Fixture repo map is fully tagged
- GIVEN a small fixture repo with a web app, an API and a database declared in `docker-compose.yml`
- WHEN `system-map` produces its map
- THEN every element and every relationship in the map carries a certainty level
- AND no element is shown without one

#### Scenario: Declared but not observed
- GIVEN `docker-compose.yml` declares a `redis` service
- AND no code that connects to Redis was found
- WHEN `system-map` tags the `redis` element
- THEN it is "inferred (from `docker-compose.yml`)"
- AND it is not "verified"

#### Scenario: Named in docs, not found in code
- GIVEN the README says the system sends email through a mail provider
- AND no code or config that talks to a mail provider was found
- WHEN `system-map` adds the mail provider to the map
- THEN it is "unknown" or "refuted", with the README named as the only source
- AND it is not shown as an established external system

#### Scenario: Nothing could be checked
- GIVEN `system-map` can read the repo's file names but cannot run or search it
- WHEN it presents the map
- THEN the elements are tagged "inferred (from file names)" or "unknown"
- AND the map is still presented as a valid result

### Requirement: Certainty comes from verify
When `system-map` establishes the certainty of a map element, the `system-map` skill SHALL use `verify` to check it.
**Status**: proposed · **Source**: A4, V1, S2c handover

#### Scenario: Relationship between containers
- GIVEN the map claims "the worker reads from the API's database"
- WHEN `system-map` tags that relationship
- THEN the tag is the level `verify` reported for the claim
- AND `system-map` does not assign a level of its own

### Requirement: The maintainer confirms the current-state map
When `system-map` has produced a current-state map, the `system-map` skill SHALL ask the maintainer to confirm it before any design question is asked.
**Status**: proposed · **Source**: A4

#### Scenario: Maintainer corrects an element
- GIVEN the map shows the worker as "inferred (from directory name)"
- WHEN the maintainer says "the worker was retired last year"
- THEN the map is updated before anything else happens
- AND the correction is recorded as coming from the maintainer, not as "verified (ran it)" or "verified (read it)"

#### Scenario: Unknowns are shown before asking
- GIVEN the map has two "unknown" elements
- WHEN `system-map` asks the maintainer to confirm the map
- THEN the two unknown elements are listed first in the request

### Requirement: Owns the communication convention
The `system-map` skill SHALL define the top-down communication convention in a plain-text reference file named `COMMUNICATION.md`.
**Status**: decided · **Source**: C1, P3

#### Scenario: Another skill uses the convention
- GIVEN `architecture-design` needs to present a design top-down
- WHEN its instructions refer to the convention
- THEN they refer to "`system-map`'s `COMMUNICATION.md`" by skill name
- AND they do not use a file path into `system-map`'s folder

### Requirement: No output style
The `system-map` skill SHALL deliver the communication convention without relying on an output style.
**Status**: decided · **Source**: C2, P3

#### Scenario: Runtime without output styles
- GIVEN `system-map` runs in a runtime that has no output styles
- WHEN it presents a map
- THEN it still follows the top-down convention from `COMMUNICATION.md`

### Requirement: Works without a pointer in global instructions
The `system-map` skill SHALL follow its communication convention when the user's global instructions do not mention it.
**Status**: proposed · **Source**: C3

#### Scenario: Fresh home directory
- GIVEN a user whose global instructions say nothing about `COMMUNICATION.md` or `verify`
- WHEN they invoke `system-map`
- THEN the map is presented top-down with certainty levels, as it is for the maintainer
