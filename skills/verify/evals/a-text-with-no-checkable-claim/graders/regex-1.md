---
type: regex
pattern: '\brefuted\b\s*[:(-]|verified \((ran|read) it\)'
flags: i
match: not_contains
weight: 1
---

Deterministic check (not_contains /\brefuted\b\s*[:(-]|verified \((ran|read) it\)/).
