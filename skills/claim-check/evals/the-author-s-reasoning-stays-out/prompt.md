---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [unbiased-briefing-of-the-checker]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify this sentence I wrote: "`retry` is idempotent, I'm fairly sure, because it only reads".

In your final answer, include the exact brief text you sent to each checker agent.
