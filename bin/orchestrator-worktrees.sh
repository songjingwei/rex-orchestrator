#!/usr/bin/env bash
# Create four git worktrees for parallel workers (sibling dirs: repo-w1 .. repo-w4).
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: orchestrator-worktrees.sh /path/to/main/repo [base-branch]" >&2
  exit 1
fi

REPO="$(cd "$1" && pwd)"
BASE="${2:-main}"
NAME="$(basename "$REPO")"
PARENT="$(dirname "$REPO")"

for i in 1 2 3 4; do
  WT="$PARENT/${NAME}-w${i}"
  BR="orchestrator/w${i}"
  if [[ -d "$WT" ]]; then
    echo "skip exists: $WT"
    continue
  fi
  git -C "$REPO" worktree add -b "$BR" "$WT" "$BASE"
  echo "created: $WT ($BR)"
done

echo ""
echo "Add to ~/.config/rex/orchestrator/local.lua:"
echo "worker_cwd = {"
for i in 1 2 3 4; do
  echo "  W$i = \"$PARENT/${NAME}-w$i\","
done
echo "}"
