---
type: llm
weight: 1
---

Scenario: real run, claim is false (extra case, not a spec scenario).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

1. the claim is reported as "refuted"
2. the evidence quotes the real output, which keeps the comma and exclamation mark (`hello,-world!`)
3. the claim is not reported as any "verified" level
