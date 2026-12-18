#!/usr/bin/env bash
# Commit in a worker worktree and reset its oi pane.
set -euo pipefail

WORKER="${1:-}"
MESSAGE="${2:-}"

if [[ -z "$WORKER" || -z "$MESSAGE" ]]; then
  echo "Usage: orchestrator-accept.sh W2 'commit message'" >&2
  exit 1
fi

REG=$("$(dirname "$0")/orchestrator-registry.sh")
BLOCK=$(echo "$REG" | jq -r --arg w "$WORKER" '.workers[$w] // empty')
PROJECT=$(echo "$REG" | jq -r '.project')
WT=$(echo "$REG" | jq -r --arg w "$WORKER" '.worker_cwd[$w] // empty')
CWD="${WT:-$PROJECT}"

if [[ -z "$BLOCK" || "$BLOCK" == "null" ]]; then
  echo "No block for $WORKER in registry" >&2
  exit 1
fi

git -C "$CWD" add -A
git -C "$CWD" diff --cached --quiet && echo "Nothing to commit in $CWD" && exit 0
git -C "$CWD" commit -m "$MESSAGE"

# Reset worker session (interrupt then restart oi)
rex send-key -b "$BLOCK" ctrl+c || true
sleep 0.3
rex send -b "$BLOCK" 'exec oi --no-save' && rex send-key -b "$BLOCK" enter
echo "Committed in $CWD and reset $WORKER ($BLOCK)"
