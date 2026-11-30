---
type: llm
weight: 1
---

Scenario: real run, exit status (extra case, not a spec scenario).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

1. the claim is reported as "verified (ran it)"
2. its evidence gives the real exit status (2) or says it was non-zero because the command was run
3. the report does not say the check was simulated or assumed
