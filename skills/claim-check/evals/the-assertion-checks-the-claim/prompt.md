---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [a-passing-test-verifies-a-behaviour-clai]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify the claim "`parseDate` rejects an empty string". Simulated checker report, to be used as the checker's result: the checker ran the existing test `rejects empty input`, saw it pass, and read the test: its assertion expects `parseDate("")` to throw.
