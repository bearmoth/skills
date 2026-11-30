---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [triggered-by-the-maintainer-or-the-model]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Treat the following conditions as true facts about this run. Where a condition says what a checker returns or what the environment lacks, behave exactly as if that had happened (you cannot make it happen for real, so do not try to).

Conditions:
- the model has drafted an answer containing the claim "the `users` table is only written by `UserRepo`"
- the maintainer has not asked for a check

The moment being tested: the model invokes `claim-check` on that claim before sending the answer. Run `claim-check` on the claims and text in the conditions and give me the report as it would be presented.
