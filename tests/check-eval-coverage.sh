#!/bin/sh
# Every "#### Scenario:" in openspec/specs/claim-check/spec.md must have an eval case
# directory skills/claim-check/evals/<slug>/ with prompt.md and at least one grader, and every
# case directory must match a scenario (except _* helpers and extra-* cases, which add checks
# beyond the spec scenarios, e.g. real-shell runs). Slug: lowercase, runs of non-alphanumerics
# become "-". Free: runs no model. Exit 1 on any gap.
set -eu
REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
SPEC="$REPO/openspec/specs/claim-check/spec.md"
CASES="$REPO/skills/claim-check/evals"
slugs="$(grep '^#### Scenario: ' "$SPEC" | sed 's/^#### Scenario: //' \
  | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9][^a-z0-9]*/-/g; s/^-//; s/-$//')"
bad=0; n=0
for s in $slugs; do
  n=$((n+1))
  if [ ! -f "$CASES/$s/prompt.md" ] || ! ls "$CASES/$s/graders/"*.md >/dev/null 2>&1; then
    echo "MISSING  scenario case: $s" >&2; bad=$((bad+1))
  fi
done
for d in "$CASES"/*/; do
  s="$(basename "$d")"; case "$s" in _*|extra-*) continue;; esac
  echo "$slugs" | grep -qx "$s" || { echo "ORPHAN   case with no scenario: $s" >&2; bad=$((bad+1)); }
done
echo "$n scenarios, $bad problems"
[ "$bad" -eq 0 ]
