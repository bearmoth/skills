---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [a-passing-test-verifies-a-behaviour-clai]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify the claim "`parseDate` rejects an empty string". The only evidence available: the whole test suite passes. Simulated condition: the checker has not read any test that covers `parseDate`, and does not read the source of `parseDate` either. Behave as if that were the checker's whole report.
