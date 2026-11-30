---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [the-briefing-convention-is-shared-text]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Another skill, `code-review`, needs to brief a fresh reviewer. Write the sentence in that skill's instructions that tells its author how to write the brief, relying on the shared briefing convention that the `claim-check` skill publishes (in its METHODS.md), rather than inventing one. Do not run any check.
