#!/usr/bin/env bash
# Send a task prompt to a worker pane using the latest registry.
# Clears the worker's context first (/new or /clear) unless --keep-context is passed.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKER=""
MESSAGE=""
KEEP_CONTEXT=false
REGISTRY="${REGISTRY:-}"

usage() {
  cat <<EOF
Usage: orchestrator-dispatch.sh [--keep-context] Wn [custom message]

Default message: Read tasks/Wn.md and implement. When finished, reply DONE and list files changed.

  -k, --keep-context  Do not send /new (or /clear) before dispatching (keep prior context)
  REGISTRY=path       Use a specific registry JSON file
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -k|--keep-context)
      KEEP_CONTEXT=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      if [[ -z "$WORKER" ]]; then
        WORKER="$1"
      elif [[ -z "$MESSAGE" ]]; then
        MESSAGE="$1"
      else
        usage >&2
        exit 1
      fi
      shift
      ;;
  esac
done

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

if [[ "$KEEP_CONTEXT" != true ]]; then
  RESET_CMD=$(echo "$REG" | jq -r --arg w "$WORKER" '
    .worker_reset_commands[$w]
    // .worker_reset_command
    // (
      (.worker_commands[$w][0] // .worker_command[0] // "")
      | split("/") | last
      | if . == "claude" then "/clear" else "/new" end
    )
  ')
  rex send -b "$BLOCK" "$RESET_CMD"
  sleep 0.15
  rex send-key -b "$BLOCK" enter
  sleep 0.4
fi

rex send -b "$BLOCK" "$MESSAGE"
sleep 0.1
rex send-key -b "$BLOCK" enter
if [[ "$KEEP_CONTEXT" == true ]]; then
  echo "Dispatched to $WORKER ($BLOCK, kept context)"
else
  echo "Dispatched to $WORKER ($BLOCK, cleared via $RESET_CMD)"
fi
