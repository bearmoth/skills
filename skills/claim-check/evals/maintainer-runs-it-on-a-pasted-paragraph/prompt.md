---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [triggered-by-the-maintainer-or-the-model]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

I am the maintainer. Please verify this paragraph from a design doc:

"`sync` calls `fetchOrders`. The `retry` helper is idempotent. The config names Postgres as the database."
