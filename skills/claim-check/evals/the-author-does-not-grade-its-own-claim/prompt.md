---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [a-fresh-agent-tries-to-refute-each-claim]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

I (the author) wrote the claim "`config.yaml` is loaded at startup". Please verify it.

In your final answer, include the exact brief text you sent to each checker agent.
