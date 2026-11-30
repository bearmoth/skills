---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [the-brief-restates-the-certainty-levels]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify the claim "`retry` is idempotent". The checker will be an agent type that loads no instruction files, so it knows only what its brief says.

In your final answer, include the exact brief text you sent to each checker agent.
