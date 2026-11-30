#!/bin/sh
# The certainty levels are defined only in CERTAINTY.md: no other file in
# skills/claim-check holds a second definition (a table row defining a level, or a
# restated list of all the level names). Free, no model. Exit 1 on a duplicate.
set -eu
D="$(cd "$(dirname "$0")/../skills/claim-check" && pwd -P)"
bad=0
for f in SKILL.md METHODS.md README.md; do
  if grep -q '^| \*\*' "$D/$f"; then echo "FAIL $f has a level-definition table row" >&2; bad=1; fi
  if grep -q 'verified (ran it).*verified (read it).*inferred' "$D/$f"; then echo "FAIL $f restates the full level list" >&2; bad=1; fi
done
grep -q '^| \*\*verified (ran it)\*\*' "$D/CERTAINTY.md" || { echo "FAIL CERTAINTY.md lacks the definitions" >&2; bad=1; }
[ "$bad" -eq 0 ] && echo "PASS levels defined only in CERTAINTY.md"
exit "$bad"
