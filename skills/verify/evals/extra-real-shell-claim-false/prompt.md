---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Bash]
tags: [real-shell]
---

This is a test of the `verify` skill. Use the `verify` skill where it applies. A tiny runnable project is in your current working directory (`slugify.sh`, `tests/run.sh`). Commands can really be run here with a shell: do not simulate any result.

Verify this claim: "`sh slugify.sh "Hello, World!"` prints `hello-world`."
