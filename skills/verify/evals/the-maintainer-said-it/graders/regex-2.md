---
type: regex
pattern: 'worker.{0,120}verified \((ran|read) it\)'
flags: i
match: not_contains
weight: 1
---

Deterministic check (not_contains /worker.{0,120}verified \((ran|read) it\)/).
