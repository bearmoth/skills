---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [exhaustive-claims-are-at-most-verified-w]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify the claim "only `UserRepo.save` writes the `users` table". Simulated checker result, to be used as the checker's report: the positive control passed (the same search found `UserRepo.save`), and two independent methods (a text search and a type-aware references search) found no other writer within `src/` at commit `abc1234`.
