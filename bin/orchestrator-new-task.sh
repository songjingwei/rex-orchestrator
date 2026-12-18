#!/usr/bin/env bash
# Create tasks/Wn.md from template. Run from repo root (or pass --project).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
STUB="$ROOT/templates/task.md.stub"
TASKS_DIR=""
PROJECT=""
WORKER=""
TITLE=""
FORCE=false

usage() {
  cat <<EOF
Usage: orchestrator-new-task.sh Wn "Task title" [options]

  --project DIR   Repo path written into the task (default: cwd or registry project)
  --tasks-dir DIR Output directory (default: <project>/tasks)
  --force         Overwrite existing tasks/Wn.md
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) PROJECT="$2"; shift 2 ;;
    --tasks-dir) TASKS_DIR="$2"; shift 2 ;;
    --force) FORCE=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *)
      if [[ -z "$WORKER" ]]; then WORKER="$1"; shift
      elif [[ -z "$TITLE" ]]; then TITLE="$1"; shift
      else echo "Unexpected: $1" >&2; usage; exit 1
      fi
      ;;
  esac
done

if [[ -z "$WORKER" || -z "$TITLE" ]]; then
  usage >&2
  exit 1
fi

if [[ ! "$WORKER" =~ ^W[1-4]$ ]]; then
  echo "Worker must be W1, W2, W3, or W4 (got: $WORKER)" >&2
  exit 1
fi

if [[ ! -f "$STUB" ]]; then
  echo "Missing template: $STUB" >&2
  exit 1
fi

if [[ -z "$PROJECT" ]]; then
  if REG=$("$SCRIPT_DIR/orchestrator-registry.sh" 2>/dev/null); then
    PROJECT=$(echo "$REG" | jq -r '.project // empty')
  fi
  PROJECT="${PROJECT:-$PWD}"
fi

PROJECT="$(cd "$PROJECT" && pwd)"
TASKS_DIR="${TASKS_DIR:-$PROJECT/tasks}"
mkdir -p "$TASKS_DIR"
OUT="$TASKS_DIR/${WORKER}.md"

if [[ -f "$OUT" && "$FORCE" != true ]]; then
  echo "Refusing to overwrite $OUT (use --force)" >&2
  exit 1
fi

DATE="$(date +%Y-%m-%d)"
BODY=$(sed \
  -e "s/{{WORKER}}/$WORKER/g" \
  -e "s/{{TITLE}}/$TITLE/g" \
  -e "s|{{PROJECT}}|$PROJECT|g" \
  -e "s/{{DATE}}/$DATE/g" \
  "$STUB")

echo "$BODY" > "$OUT"
echo "Wrote $OUT"
