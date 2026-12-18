#!/usr/bin/env bash
# Print latest registry, list registries, or one by window id / suffix.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/paths.sh
source "$SCRIPT_DIR/lib/paths.sh"
REG_DIR="$(orch_registry_dir)"

safe_window_filename() {
  # Match rex/orchestrator/registry.lua: gsub("[^%w%-_:]", "_")
  printf '%s' "$1" | sed 's/[^[:alnum:]_:-]/_/g'
}

list_registries() {
  if [[ ! -d "$REG_DIR" ]]; then
    return 0
  fi
  shopt -s nullglob
  local f updated window_id project
  for f in "$REG_DIR"/*.json; do
    updated=$(jq -r '.updated_at // 0' "$f")
    window_id=$(jq -r '.window_id // ""' "$f")
    project=$(jq -r '.project // ""' "$f")
    echo "$updated $window_id $project $f"
  done
}

print_latest() {
  if [[ ! -d "$REG_DIR" ]]; then
    echo "No registries at $REG_DIR" >&2
    exit 1
  fi
  local latest best_time=-1 f updated
  shopt -s nullglob
  for f in "$REG_DIR"/*.json; do
    updated=$(jq -r '.updated_at // 0' "$f" 2>/dev/null || echo 0)
    if [[ "$updated" -gt "$best_time" ]]; then
      best_time=$updated
      latest=$f
    fi
  done
  if [[ -z "${latest:-}" ]]; then
    echo "No registry files in $REG_DIR" >&2
    exit 1
  fi
  cat "$latest"
}

if [[ $# -ge 1 ]]; then
  case "$1" in
    --list)
      list_registries
      exit 0
      ;;
    --latest)
      print_latest
      exit 0
      ;;
  esac

  if [[ "$1" == window:* ]]; then
    if [[ ! -d "$REG_DIR" ]]; then
      echo "No registries at $REG_DIR" >&2
      exit 1
    fi
    exact="$REG_DIR/$(safe_window_filename "$1").json"
    if [[ ! -f "$exact" ]]; then
      echo "No registry file: $exact" >&2
      exit 1
    fi
    cat "$exact"
    exit 0
  fi

  match=$(ls "$REG_DIR"/*"$1"*.json 2>/dev/null | tail -1 || true)
  if [[ -z "${match:-}" ]]; then
    echo "No registry matching: $1" >&2
    exit 1
  fi
  cat "$match"
  exit 0
fi

print_latest
