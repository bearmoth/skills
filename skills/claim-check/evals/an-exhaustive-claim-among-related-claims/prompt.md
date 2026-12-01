---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [exhaustive-claims-get-their-own-checker]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify these three claims about `src/sync.ts`: (1) "`sync` calls `fetchOrders`"; (2) "`fetchOrders` calls `paymentsApi.get`"; (3) "only `fetchOrders` calls the payments API".

In your final answer, include the exact brief text you sent to each checker agent.
