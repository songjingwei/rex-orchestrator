#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/paths.sh
source "$BIN_DIR/lib/paths.sh"
REX_CONFIG_DIR="$(rex_config_dir)"
ORCH_SRC="$ROOT/rex/orchestrator"
ORCH_DST="$REX_CONFIG_DIR/orchestrator"
INIT="$REX_CONFIG_DIR/init.lua"
MARKER_BEGIN="=== rex-orchestrator (BEGIN) ==="
MODE="symlink"

usage() {
  cat <<EOF
Usage: install.sh [--copy|--symlink] [--uninstall]

  --symlink   Link $ORCH_DST -> repo (default)
  --copy      Copy orchestrator Lua into $ORCH_DST
  --uninstall Remove install marker and $ORCH_DST
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy) MODE=copy ; shift ;;
    --symlink) MODE=symlink ; shift ;;
    --uninstall) MODE=uninstall ; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown: $1" >&2; usage; exit 1 ;;
  esac
done

mkdir -p "$REX_CONFIG_DIR"
mkdir -p "$(orch_registry_dir)"
USER_CFG_DIR="$(orch_config_dir)"
mkdir -p "$USER_CFG_DIR"
if [[ ! -f "$USER_CFG_DIR/user.json" && -f "$ROOT/templates/user.json.example" ]]; then
  cp "$ROOT/templates/user.json.example" "$USER_CFG_DIR/user.json"
  echo "Created $USER_CFG_DIR/user.json — run ./bin/orchestrator-config.sh to customize"
fi

uninstall() {
  if [[ -L "$ORCH_DST" || -d "$ORCH_DST" ]]; then
    rm -rf "$ORCH_DST"
    echo "Removed $ORCH_DST"
  fi
  if [[ -f "$INIT" ]]; then
    python3 - "$INIT" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
begin, end = "=== rex-orchestrator (BEGIN) ===", "=== rex-orchestrator (END) ==="
if begin not in text:
    sys.exit(0)
start = text.index(begin)
end = text.index(end, start) + len(end)
new = text[:start] + text[end:].lstrip("\n")
open(path, "w").write(new.rstrip() + "\n")
print(f"Removed orchestrator block from {path}")
PY
  fi
}

if [[ "$MODE" == "uninstall" ]]; then
  uninstall
  exit 0
fi

if [[ ! -d "$ORCH_SRC" ]]; then
  echo "Missing $ORCH_SRC" >&2
  exit 1
fi

rm -rf "$ORCH_DST"
if [[ "$MODE" == "symlink" ]]; then
  ln -s "$ORCH_SRC" "$ORCH_DST"
  echo "Symlinked $ORCH_DST -> $ORCH_SRC"
else
  cp -R "$ORCH_SRC" "$ORCH_DST"
  echo "Copied to $ORCH_DST"
fi

LOCAL_OVERRIDE="$ORCH_DST/local.lua"
if [[ ! -f "$LOCAL_OVERRIDE" ]]; then
  if [[ -f "$ROOT/templates/local.lua.example" ]]; then
    cp "$ROOT/templates/local.lua.example" "$LOCAL_OVERRIDE"
    echo "Created $LOCAL_OVERRIDE — edit your machine-local settings here"
  fi
fi

SNIPPET="$ROOT/rex/init-snippet.lua"
touch "$INIT"
if ! grep -q "$MARKER_BEGIN" "$INIT" 2>/dev/null; then
  {
    echo ""
    cat "$SNIPPET"
  } >> "$INIT"
  echo "Appended orchestrator block to $INIT"
else
  echo "Orchestrator block already present in $INIT"
fi

echo "Done. Run: rex config reload"
