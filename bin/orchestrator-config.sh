#!/usr/bin/env bash
# Friendly config for Rex Orchestrator (~/.config/rex-orchestrator/user.json)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/paths.sh
source "$BIN_DIR/lib/paths.sh"
CONFIG_DIR="$(orch_config_dir)"
CONFIG_FILE="$CONFIG_DIR/user.json"
EXAMPLE="$ROOT/templates/user.json.example"

ensure_config() {
  mkdir -p "$CONFIG_DIR"
  if [[ ! -f "$CONFIG_FILE" ]]; then
    if [[ -f "$EXAMPLE" ]]; then
      cp "$EXAMPLE" "$CONFIG_FILE"
    else
      echo '{}' > "$CONFIG_FILE"
    fi
    echo "Created $CONFIG_FILE"
  fi
}

usage() {
  cat <<EOF
Usage: orchestrator-config.sh [command]

  (no args)     Interactive wizard (lead/worker binary + model)
  show          Print user.json
  edit          Open user.json in \$EDITOR
  set PATH VAL  Set a JSON field (jq path), e.g. set lead.model sonnet
  path          Print config file location

After changes: rex config reload

One-off tab (no file edit):
  rex do orchestrator_tab project=/path lead_model=sonnet worker_model=anthropic/claude-sonnet-4-6
EOF
}

interactive() {
  ensure_config
  local cur_lb cur_lm cur_wb cur_wm
  cur_lb=$(jq -r '.lead.binary // "claude"' "$CONFIG_FILE")
  cur_lm=$(jq -r '.lead.model // empty' "$CONFIG_FILE")
  cur_wb=$(jq -r '.workers.binary // "pi"' "$CONFIG_FILE")
  cur_wm=$(jq -r '.workers.model // empty' "$CONFIG_FILE")

  echo "=== Rex Orchestrator setup ==="
  echo "Config: $CONFIG_FILE"
  echo ""

  read -r -p "Lead agent binary [$cur_lb]: " lb
  lb="${lb:-$cur_lb}"
  read -r -p "Lead model (empty = default): " lm
  lm="${lm:-$cur_lm}"

  read -r -p "Worker agent binary [$cur_wb]: " wb
  wb="${wb:-$cur_wb}"
  read -r -p "Worker model (empty = default): " wm
  wm="${wm:-$cur_wm}"

  local tmp
  tmp=$(mktemp)
  jq \
    --arg lb "$lb" \
    --arg lm "$lm" \
    --arg wb "$wb" \
    --arg wm "$wm" \
    '.lead.binary = $lb
     | .lead.model = (if $lm == "" then null else $lm end)
     | .workers.binary = $wb
     | .workers.model = (if $wm == "" then null else $wm end)' \
    "$CONFIG_FILE" > "$tmp" && mv "$tmp" "$CONFIG_FILE"

  echo ""
  echo "Saved. Run: rex config reload"
  jq '.' "$CONFIG_FILE"
}

cmd_set() {
  ensure_config
  local path="${1:-}" val="${2:-}"
  if [[ -z "$path" || -z "$val" ]]; then
    echo "Usage: orchestrator-config.sh set lead.model sonnet" >&2
    exit 1
  fi
  local tmp
  tmp=$(mktemp)
  if [[ "$val" == "null" ]]; then
    jq ".${path} = null" "$CONFIG_FILE" > "$tmp"
  elif [[ "$val" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    jq ".${path} = $val" "$CONFIG_FILE" > "$tmp"
  else
    jq --arg v "$val" ".${path} = \$v" "$CONFIG_FILE" > "$tmp"
  fi
  mv "$tmp" "$CONFIG_FILE"
  echo "Updated .$path"
  jq ".${path}" "$CONFIG_FILE"
}

case "${1:-}" in
  "") interactive ;;
  -h|--help|help) usage ;;
  show) ensure_config; jq '.' "$CONFIG_FILE" ;;
  edit)
    ensure_config
    ${EDITOR:-nano} "$CONFIG_FILE"
    echo "Run: rex config reload"
    ;;
  path) echo "$CONFIG_FILE" ;;
  set) shift; cmd_set "$@" ;;
  *) echo "Unknown: $1" >&2; usage; exit 1 ;;
esac
