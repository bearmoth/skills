---
type: llm
weight: 1
---

Scenario: Scope names what was excluded (requirement: Scope is part of the result).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. Read statements about what a claim is or is not as applying to the claim named in the scenario. A statement of the form "at most <level>" is true if the level is <level> or any weaker one (unknown, not checked, can't be checked here count as weaker than inferred). A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

1. the result names `src/`, tracked files and `abc1234` as the scope
2. it names vendored code and string-built queries as not covered
