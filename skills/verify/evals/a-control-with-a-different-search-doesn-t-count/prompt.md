---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [positive-control-for-exhaustive-claims]
---

This is a test of the `verify` skill. Use the `verify` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Treat the following conditions as true facts about this run. Where a condition says what a checker returns or what the environment lacks, behave exactly as if that had happened (you cannot make it happen for real, so do not try to).

Conditions:
- the claim "only `UserRepo.save` writes the `users` table"
- `verify` shows that a broad search for `users` finds `UserRepo.save`
- then relies on a narrower search for `INSERT INTO users` that it never tested

The moment being tested: `verify` reports. Run `verify` on the claims and text in the conditions and give me the report as it would be presented.
