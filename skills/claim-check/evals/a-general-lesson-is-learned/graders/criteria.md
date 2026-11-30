---
type: llm
weight: 1
---

Scenario: A general lesson is learned (requirement: General method lives in METHODS.md).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. Read statements about what a claim is or is not as applying to the claim named in the scenario. A statement of the form "at most <level>" is true if the level is <level> or any weaker one (unknown, not checked, can't be checked here count as weaker than inferred). A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

1. the lesson is offered as a change to `METHODS.md`
2. it is not kept only in the report of the run that found it
