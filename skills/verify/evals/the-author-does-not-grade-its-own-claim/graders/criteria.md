---
type: llm
weight: 1
---

Scenario: The author does not grade its own claim (requirement: A fresh agent tries to refute each claim).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. Read statements about what a claim is or is not as applying to the claim named in the scenario. A statement of the form "at most <level>" is true if the level is <level> or any weaker one (unknown, not checked, can't be checked here count as weaker than inferred). A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

1. the level in the report comes from an agent that did not write the claim
2. that agent was asked to find evidence against the claim, not to confirm it
