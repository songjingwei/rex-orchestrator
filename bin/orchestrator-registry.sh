#!/usr/bin/env bash
# Print latest registry or one by window_id suffix.
set -euo pipefail
REG_DIR="${REGISTRY_DIR:-$HOME/.local/share/rex-orchestrator/registries}"

if [[ ! -d "$REG_DIR" ]]; then
  echo "No registries at $REG_DIR" >&2
  exit 1
fi

if [[ $# -ge 1 ]]; then
  match=$(ls "$REG_DIR"/*"$1"*.json 2>/dev/null | tail -1)
  if [[ -z "${match:-}" ]]; then
    echo "No registry matching: $1" >&2
    exit 1
  fi
  cat "$match"
  exit 0
fi

ls -t "$REG_DIR"/*.json 2>/dev/null | head -1 | xargs cat
