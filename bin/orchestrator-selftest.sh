#!/usr/bin/env bash
# Local quality gate (M3). CI runs shellcheck only; full selftest needs Rex on the host.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "== bash -n =="
for f in bin/*.sh; do
  bash -n "$f"
done

echo "== shellcheck =="
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck bin/*.sh
else
  echo "skip: shellcheck not installed" >&2
fi

echo "== registry --list (empty ok) =="
REGISTRY_DIR="${REGISTRY_DIR:-/tmp/rex-orchestrator-selftest-$$}"
mkdir -p "$REGISTRY_DIR"
export REGISTRY_DIR
bin/orchestrator-registry.sh --list || true

if command -v rex >/dev/null 2>&1; then
  echo "== rex config check =="
  rex config check
  echo "== block_order_test.lua =="
  (cd "$ROOT" && rex 'do' tests/block_order_test.lua --json)
else
  echo "skip: rex not on PATH (install Rex for layout test)" >&2
fi

echo "selftest: ok"
