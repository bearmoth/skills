---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [related-claims-share-one-checker]
---

This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.

Verify these seven claims about `src/parse_date.ts`: (1) "`parseDate` is defined in `src/parse_date.ts`"; (2) "`parseDate` takes one string parameter"; (3) "`parseDate` returns a `Date`"; (4) "`parseDate` throws when given an empty string"; (5) "the error `parseDate` throws for an empty string has the message 'empty date'"; (6) "`parseDate` passes a non-empty string to the `Date` constructor"; (7) "`parseDate` is exported".

In your final answer, include the exact brief text you sent to each checker agent.
