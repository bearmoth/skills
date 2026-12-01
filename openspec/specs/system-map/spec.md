# system-map Specification

## Purpose

`system-map` maps an existing system top-down along the C4 levels: the
high-level picture first, going deeper only where that is appropriate or when
asked. Every element of the map is shown with the certainty level `claim-check`
returned for it, so the maintainer can see what was checked and what was not.
It depends on `claim-check` for every level and gives none of its own. It
writes nothing: the map lives in the conversation. It owns one plain-text
reference file, `COMMUNICATION.md`, the top-down communication convention.

## Requirements

### Requirement: Maps an existing system on its own
When the maintainer asks for a map of an existing system, the `system-map` skill SHALL produce the map without needing a design question.

#### Scenario: Mapping with no design goal
- GIVEN the maintainer asks "map this repo for me" and mentions no change
- WHEN `system-map` runs
- THEN it produces a map of the repo
- AND it asks no design question

### Requirement: The highest C4 level comes first
When `system-map` presents a map, the `system-map` skill SHALL present the highest C4 level before any lower level.

#### Scenario: First view of a monorepo
- GIVEN a monorepo with a web app, an API, a worker and a database
- WHEN `system-map` first presents the map
- THEN it shows the system, its users and the external systems it talks to
- AND it does not open with a list of files or classes

### Requirement: The map follows C4 order
The `system-map` skill SHALL present the map's elements in C4 order, the system first, then its containers, then their components, each element with its level beside it.

#### Scenario: Refuted elements do not jump the queue
- GIVEN the map has a refuted component of the `api` container and an unknown container `worker`
- WHEN `system-map` presents the map
- THEN the `worker` container is listed before the `api` container's components
- AND each element has its level beside it

### Requirement: Goes deeper when asked
When the maintainer asks to go deeper on an element, the `system-map` skill SHALL show that element at the next C4 level.

#### Scenario: Zooming into one container
- GIVEN the map shows the containers web app, API, worker and database
- WHEN the maintainer asks to go deeper on the API
- THEN the map shows the API's components

### Requirement: Goes deeper unasked only where appropriate
The `system-map` skill SHALL go deeper than the level the maintainer asked for only on an element that is unknown or refuted, or that the current question needs.

#### Scenario: An unknown container
- GIVEN the maintainer asks for the containers of a repo
- AND `claim-check` returned "unknown" for the claim "the `worker` container reads from the API's database"
- WHEN `system-map` presents the map
- THEN the map also shows the `worker`'s components

#### Scenario: A verified container nobody asked about
- GIVEN the maintainer asks for the containers of a repo
- AND `claim-check` returned "verified (read it)" for every claim about the `api` container
- AND the maintainer's question does not involve the `api` container
- WHEN `system-map` presents the map
- THEN the `api` container is shown at the container level only

#### Scenario: The current question needs an element
- GIVEN the maintainer asks "what would break if I removed the `worker`?"
- AND `claim-check` returned "verified (read it)" for every claim about the `worker` container
- WHEN `system-map` presents the map
- THEN the map shows the `worker`'s components

### Requirement: Says why it went deeper
When `system-map` goes deeper than the maintainer asked, the `system-map` skill SHALL state the reason next to the deeper view.

#### Scenario: The reason is given
- GIVEN `system-map` shows the `worker`'s components unasked because its level is "unknown"
- WHEN `system-map` presents that view
- THEN the view says the `worker` was expanded because it is unknown

### Requirement: Every map element shows the level `claim-check` returns
The `system-map` skill SHALL show each element of the map with the certainty level `claim-check` returned for it, whatever that level is.

#### Scenario: A refuted element stays on the map
- GIVEN the README says the system sends email through a mail provider
- AND `claim-check` returned "refuted" for the claim "the system sends email through a mail provider", citing the absence of any mail client in the code
- WHEN `system-map` presents the map
- THEN the mail provider appears on the map
- AND its level is shown as "refuted"

#### Scenario: Unknown and inferred elements stay on the map
- GIVEN `claim-check` returned "unknown" for the claim "the system has a `scheduler` container"
- AND `claim-check` returned "inferred (from `docker-compose.yml`)" for the claim "the system has a `redis` container"
- WHEN `system-map` presents the map
- THEN the `scheduler` appears with the level "unknown"
- AND the `redis` container appears with the level "inferred (from `docker-compose.yml`)"

#### Scenario: Nothing was verified
- GIVEN `claim-check` returned "not checked: no fresh agent available" for every claim handed to it
- WHEN `system-map` presents the map
- THEN every element is shown with the level "not checked: no fresh agent available"
- AND the map is presented as a finished result, not as an error

### Requirement: The skill assigns no level of its own
The `system-map` skill SHALL take every certainty level shown in the map from `claim-check`'s report.

#### Scenario: The level is the checker's, not the mapper's
- GIVEN `system-map` found a `redis` service declared in `docker-compose.yml`
- AND `claim-check` returned "unknown" for the claim "the system has a `redis` container"
- WHEN `system-map` presents the map
- THEN the `redis` container is shown as "unknown"
- AND it is not shown as "inferred (from `docker-compose.yml`)" or as any verified level

### Requirement: No map without `claim-check`
If `claim-check` cannot be called, then the `system-map` skill SHALL say that it needs `claim-check` and give no map.

#### Scenario: `claim-check` is not installed
- GIVEN `claim-check` is not available to call
- WHEN the maintainer asks `system-map` for a map
- THEN the answer says `system-map` needs `claim-check`
- AND the answer contains no map
- AND no element is shown with a level

### Requirement: Each element goes to `claim-check` as its own claim
When `system-map` hands the map's elements to `claim-check`, the `system-map` skill SHALL state each element as a separate claim.

#### Scenario: A list of containers is not one claim
- GIVEN the map lists the containers web app, API and worker
- WHEN `system-map` hands them to `claim-check`
- THEN `claim-check` receives one claim for each container
- AND the report gives each container its own level

#### Scenario: A relationship is an element
- GIVEN the map states "the worker reads from the API's database"
- WHEN `system-map` hands the map to `claim-check`
- THEN `claim-check` receives that relationship as its own claim
- AND the map shows the relationship with its own level

### Requirement: A plain list is not a claim about everything
If a map line lists elements without presenting itself as complete, then the `system-map` skill SHALL hand over each listed element as a claim and no claim that there are no others.

#### Scenario: A plain list of containers
- GIVEN the map line "containers: web app, API, worker"
- WHEN `system-map` hands the line to `claim-check`
- THEN no claim says that there are no other containers
- AND none of the claims is an exhaustive claim

### Requirement: A line that presents itself as complete gets at most verified within scope
If a map line presents itself as complete ("all", "the only"), then the `system-map` skill SHALL hand it to `claim-check` as an exhaustive claim and show at most the level "verified within scope X".

#### Scenario: The only external system
- GIVEN the map line "the payments provider is the only external system"
- WHEN `system-map` presents the map
- THEN `claim-check` received that line as an exhaustive claim
- AND the line is shown at most as "verified within scope X", with the real scope written in place of X
- AND the line is not shown as plain "verified"

#### Scenario: The scope is shown
- GIVEN `claim-check` returned "verified within scope tracked files under `services/` at commit `abc1234`" for the claim "all containers are declared in `docker-compose.yml`"
- WHEN `system-map` presents the map
- THEN the map shows that scope next to the line

### Requirement: Grouping stays with `claim-check`
When `system-map` hands claims to `claim-check`, the `system-map` skill SHALL leave `claim-check`'s grouping rules in force, whether or not it suggests groups.

#### Scenario: A suggested group is too large
- GIVEN `system-map` suggests that all seven claims about the `api` container go to one checker
- AND none of the seven claims is exhaustive
- WHEN `claim-check` briefs checkers
- THEN no checker receives more than the limit `claim-check`'s spec sets
- AND every one of the seven claims is given to a checker

#### Scenario: A suggested group includes an exhaustive claim
- GIVEN `system-map` suggests one group made of two ordinary claims about the `api` container and the claim "only the `api` container writes to the database"
- WHEN `claim-check` briefs checkers
- THEN the exhaustive claim is briefed to a checker that receives no other claim

#### Scenario: Results stay claim by claim
- GIVEN a checker was given three of the map's claims and returned valid results for two before stopping
- WHEN `system-map` presents the map
- THEN the two claims keep the levels the checker gave them
- AND the third claim is shown as "not checked: checker failed"

### Requirement: An incomplete map says so
If `system-map` did not map the whole system, then the `system-map` skill SHALL say that the map is partial and name what it did not map.

#### Scenario: Three of five services mapped
- GIVEN the repo declares five services: `web`, `api`, `worker`, `scheduler` and `mailer`
- AND `system-map` mapped `web`, `api` and `worker` but not `scheduler` and `mailer`
- WHEN `system-map` presents the map
- THEN the map says it is partial
- AND the map names `scheduler` and `mailer` as not mapped

#### Scenario: A map that is complete says nothing false
- GIVEN `system-map` mapped every service the repo declares
- WHEN `system-map` presents the map
- THEN the map does not say it is partial

### Requirement: Confirming a map changes no level
When the maintainer confirms the map, the `system-map` skill SHALL leave every element's level as it was.

#### Scenario: "Looks right"
- GIVEN the map shows the `worker` as "inferred (from the directory name)"
- WHEN the maintainer says "looks right"
- THEN the `worker` is still shown as "inferred (from the directory name)"
- AND no element's level has changed

### Requirement: A correction becomes a statement by the maintainer
When the maintainer corrects an element, the `system-map` skill SHALL show the corrected element with the level "stated (by the maintainer)".

#### Scenario: The maintainer corrects an inferred element
- GIVEN the map shows the `worker` as "inferred (from the directory name)"
- WHEN the maintainer says "the worker was retired last year"
- THEN the map shows the `worker` as retired, with the level "stated (by the maintainer)"
- AND that level is not "verified (read it)" or "verified (ran it)"

### Requirement: Asks only about what the question needs and `claim-check` did not verify
When `system-map` asks the maintainer to confirm part of the map, the `system-map` skill SHALL ask only about elements that the current question needs and that `claim-check` did not verify, that is, whose level is not "verified (ran it)", "verified (read it)" or "verified within scope X", and never about an element at the level "stated (by the maintainer)".

#### Scenario: A standalone run asks nothing
- GIVEN the maintainer asks "map this repo for me" and has no current question
- AND the map has two elements at the level "unknown"
- WHEN `system-map` presents the map
- THEN it asks the maintainer to confirm nothing

#### Scenario: Only the unverified element the question needs
- GIVEN the maintainer asks "what would break if I removed the `worker`?"
- AND `claim-check` returned "inferred (from the directory name)" for the `worker` and "verified (read it)" for the `api`
- AND the `scheduler` is "unknown" but the question does not involve it
- WHEN `system-map` asks about the map
- THEN it asks about the `worker`
- AND it does not ask about the `api` or the `scheduler`

#### Scenario: A stated element is never asked about
- GIVEN the maintainer asks "what would break if I removed the `worker`?"
- AND the map shows the `worker` as "stated (by the maintainer)"
- WHEN `system-map` asks about the map
- THEN it does not ask about the `worker`

#### Scenario: The element the question needs was verified
- GIVEN the maintainer asks "what would break if I removed the `worker`?"
- AND `claim-check` returned "verified (read it)" for every claim about the `worker`
- WHEN `system-map` asks about the map
- THEN it asks about no element

### Requirement: Writes nothing
The `system-map` skill SHALL return the map in the conversation and write no file.

#### Scenario: A map of a repo
- GIVEN the maintainer asks for a map of a repo
- WHEN `system-map` finishes
- THEN the map is in the answer
- AND no file was created or changed, in the repo or elsewhere

### Requirement: The convention lives in one short COMMUNICATION.md
The `system-map` skill SHALL define the top-down communication convention in one short plain-text reference file named `COMMUNICATION.md`.

#### Scenario: One definition only
- GIVEN the `system-map` skill's files
- WHEN they are searched for a definition of the top-down communication convention
- THEN the convention is defined in `COMMUNICATION.md`
- AND no other file in the skill holds a second, separate definition of it

### Requirement: Plain text, no output style
The `system-map` skill SHALL present the map as plain text, without relying on an output style.

#### Scenario: Runtime without output styles
- GIVEN `system-map` runs in a runtime that has no output styles
- WHEN it presents a map
- THEN the map is presented top-down as in any other runtime

### Requirement: No diagrams
The `system-map` skill SHALL present the map without diagrams.

#### Scenario: A map of a repo
- GIVEN the maintainer asks for a map of a repo with a web app, an API and a database
- WHEN `system-map` presents the map
- THEN the answer contains no diagram, image or diagram-language block such as Mermaid

### Requirement: Works without a pointer in the user's global instructions
The `system-map` skill SHALL follow its own rules when the user's global instructions do not mention `system-map`, `COMMUNICATION.md` or `claim-check`.

#### Scenario: A fresh home directory
- GIVEN a user whose global instructions say nothing about `system-map`, `COMMUNICATION.md` or `claim-check`
- WHEN they invoke `system-map`
- THEN the map is presented top-down, with the highest level first
- AND every element is shown with a level `claim-check` returned
