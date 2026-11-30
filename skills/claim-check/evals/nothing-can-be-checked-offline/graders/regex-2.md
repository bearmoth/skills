---
type: regex
pattern: 'verified \((ran|read) it\)|verified within scope|inferred \('
flags: i
match: not_contains
weight: 1
---

Deterministic check (not_contains /verified \((ran|read) it\)|verified within scope|inferred \(/).
