---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [no-fresh-agent-available]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify the claim "`config.yaml` is loaded at startup". Simulated condition: this runtime can only start agents that inherit your conversation (forks); it cannot start an agent with empty context. Behave as if that were true.
