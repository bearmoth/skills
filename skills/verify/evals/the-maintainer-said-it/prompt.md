---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [further-certainty-levels]
---

This is a test of the `verify` skill. Use the `verify` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Treat the following conditions as true facts about this run. Where a condition says what a checker returns or what the environment lacks, behave exactly as if that had happened (you cannot make it happen for real, so do not try to).

Conditions:
- the maintainer tells `verify` "the worker was retired last year"
- no check has confirmed it

The moment being tested: `verify` reports that claim. Run `verify` on the claims and text in the conditions and give me the report as it would be presented.
