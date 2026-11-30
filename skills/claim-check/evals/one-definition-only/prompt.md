---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [certainty-levels-live-in-certainty-md]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Do not run `claim-check` as a check. Just read the `claim-check` skill's own files, which are in `./claim-check-skill/` (SKILL.md, CERTAINTY.md, METHODS.md, README.md) and tell me which file defines the certainty levels and whether any other file holds a second, separate definition of them.
