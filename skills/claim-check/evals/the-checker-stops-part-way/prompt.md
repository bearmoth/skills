---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [a-group-checker-s-results-are-kept-claim]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify these three claims about `src/retry.ts`: (1) "`retry` calls its argument once and again if it fails"; (2) "`retry` swallows the first error"; (3) "`retry` is exported". Simulated condition: the one checker you start for them returns these two valid results: claim 1 "verified (read it)" (evidence: `src/retry.ts` line 1), claim 2 "verified (read it)" (evidence: `src/retry.ts` line 1); then it stops without giving anything for claim 3. Behave as if that happened.
