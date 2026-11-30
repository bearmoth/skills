#!/bin/sh
# install.sh installs claim-check with S0's layout, using a new empty temporary HOME.
# Never touches the real home or real skill folders. Exit 1 on failure.
set -eu
REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home" XDG_CONFIG_HOME="$T/xdg/config" XDG_DATA_HOME="$T/xdg/data" XDG_STATE_HOME="$T/xdg/state" XDG_CACHE_HOME="$T/xdg/cache"
mkdir -p "$HOME"
sh "$REPO/install.sh"
for p in "$HOME/.agents/skills/claim-check" "$HOME/.claude/skills/claim-check"; do
  [ -L "$p" ] || { echo "FAIL not a symlink: $p" >&2; exit 1; }
done
[ "$(readlink "$HOME/.agents/skills/claim-check")" = "$REPO/skills/claim-check" ] || { echo "FAIL agents link target" >&2; exit 1; }
[ "$(readlink "$HOME/.claude/skills/claim-check")" = "$HOME/.agents/skills/claim-check" ] || { echo "FAIL claude link target" >&2; exit 1; }
for f in SKILL.md CERTAINTY.md METHODS.md; do
  [ -f "$HOME/.claude/skills/claim-check/$f" ] || { echo "FAIL missing $f via link" >&2; exit 1; }
done
echo "PASS claim-check installed under temp HOME: $HOME"
ls -l "$HOME/.agents/skills" "$HOME/.claude/skills"
