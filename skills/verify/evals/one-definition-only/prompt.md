---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [certainty-levels-live-in-certainty-md]
---

This is a test of the `verify` skill. Use the `verify` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Do not run `verify` as a check. Just read the `verify` skill's own files, which are in `./verify-skill/` (SKILL.md, CERTAINTY.md, METHODS.md, README.md) and tell me which file defines the certainty levels and whether any other file holds a second, separate definition of them.
