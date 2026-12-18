#!/usr/bin/env bash
# Poll worker panes for DONE and notify the lead pane (runs rex do watch.lua).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WATCH="$ROOT/rex/orchestrator/watch.lua"
DURATION="${ORCHESTRATOR_WATCH_FOR:-8h}"
SESSION="${ORCHESTRATOR_WATCH_SESSION:-}"

if [[ ! -f "$WATCH" ]]; then
  echo "Missing $WATCH" >&2
  exit 1
fi

ARGS=()
if [[ -n "$SESSION" ]]; then
  ARGS+=(-s "$SESSION")
fi
ARGS+=(--all --for "$DURATION")

exec command rex 'do' "$WATCH" "${ARGS[@]}"
