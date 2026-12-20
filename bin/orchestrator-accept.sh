#!/usr/bin/env bash
# Commit in a worker worktree and optionally reset its worker pane.
set -euo pipefail

NO_RESET=false
WORKER=""
MESSAGE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-reset)
      NO_RESET=true
      shift
      ;;
    *)
      if [[ -z "$WORKER" ]]; then
        WORKER="$1"
      elif [[ -z "$MESSAGE" ]]; then
        MESSAGE="$1"
      else
        echo "Usage: orchestrator-accept.sh W2 'commit message' [--no-reset]" >&2
        exit 1
      fi
      shift
      ;;
  esac
done

if [[ -z "$WORKER" || -z "$MESSAGE" ]]; then
  echo "Usage: orchestrator-accept.sh W2 'commit message' [--no-reset]" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ -n "${REGISTRY:-}" ]]; then
  if [[ ! -f "$REGISTRY" ]]; then
    echo "Registry file not found: $REGISTRY" >&2
    exit 2
  fi
  REG=$(cat "$REGISTRY")
else
  if ! REG=$("$SCRIPT_DIR/orchestrator-registry.sh"); then
    echo "Failed to load registry (set REGISTRY=path to a registry JSON file)" >&2
    exit 2
  fi
fi

BLOCK=$(echo "$REG" | jq -r --arg w "$WORKER" '.workers[$w] // empty')
PROJECT=$(echo "$REG" | jq -r '.project')
WT=$(echo "$REG" | jq -r --arg w "$WORKER" '.worker_cwd[$w] // empty')
CWD="${WT:-$PROJECT}"
RESET_SHELL=$(echo "$REG" | jq -r --arg w "$WORKER" '
  .worker_reset_shells[$w] // .worker_reset_shell // "exec pi --no-session --approve"
')

if [[ -z "$BLOCK" || "$BLOCK" == "null" ]]; then
  echo "No block for $WORKER in registry" >&2
  exit 2
fi

if [[ -z "$PROJECT" || "$PROJECT" == "null" ]]; then
  echo "Registry missing project path" >&2
  exit 2
fi

git -C "$CWD" add -A
git -C "$CWD" diff --cached --quiet && echo "Nothing to commit in $CWD" && exit 0
git -C "$CWD" commit -m "$MESSAGE"

if [[ "$NO_RESET" == true ]]; then
  echo "Committed in $CWD ($WORKER); skipped pane reset (--no-reset)"
  exit 0
fi

rex send-key -b "$BLOCK" ctrl+c || true
sleep 0.3
rex send -b "$BLOCK" "$RESET_SHELL" && rex send-key -b "$BLOCK" enter
echo "Committed in $CWD and reset $WORKER ($BLOCK)"
