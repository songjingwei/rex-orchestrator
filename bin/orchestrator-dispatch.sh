#!/usr/bin/env bash
# Send a task prompt to a worker pane using the latest registry.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKER="${1:-}"
MESSAGE="${2:-}"
REGISTRY="${REGISTRY:-}"

usage() {
  cat <<EOF
Usage: orchestrator-dispatch.sh Wn [custom message]

Default message: Read tasks/Wn.md and implement. When finished, reply DONE and list files changed.

  REGISTRY=path   Use a specific registry JSON file
EOF
}

if [[ -z "$WORKER" ]]; then
  usage >&2
  exit 1
fi

if [[ -z "$MESSAGE" ]]; then
  MESSAGE="Read tasks/${WORKER}.md and implement. When finished, reply DONE and list files changed."
fi

if [[ -n "$REGISTRY" ]]; then
  if [[ ! -f "$REGISTRY" ]]; then
    echo "Registry not found: $REGISTRY" >&2
    exit 2
  fi
  REG=$(cat "$REGISTRY")
else
  if ! REG=$("$SCRIPT_DIR/orchestrator-registry.sh"); then
    echo "No registry; open an orchestrator tab first" >&2
    exit 2
  fi
fi

BLOCK=$(echo "$REG" | jq -r --arg w "$WORKER" '.workers[$w] // empty')
if [[ -z "$BLOCK" || "$BLOCK" == "null" ]]; then
  echo "No block for $WORKER" >&2
  exit 2
fi

rex send -b "$BLOCK" "$MESSAGE"
rex send-key -b "$BLOCK" enter
echo "Dispatched to $WORKER ($BLOCK)"
