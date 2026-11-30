---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
disallowed_tools: [Agent]
tags: [no-fresh-agent-available]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify these three claims: (1) "`sync` calls `fetchOrders`"; (2) "`config.yaml` names postgres as the database"; (3) "`retry` is idempotent". Condition: this runtime cannot start another agent (the agent tool is removed).
