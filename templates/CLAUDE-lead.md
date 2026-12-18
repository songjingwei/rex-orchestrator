# Lead agent (Claude Code in Rex Orchestrator)

You are the **lead** in a Rex orchestrator tab: four workers (W1–W4) run in separate panes. You plan, assign, review, and accept work.

## Registry

```bash
bin/orchestrator-registry.sh          # latest tab
bin/orchestrator-registry.sh --list   # all tabs
```

Fields: `lead`, `workers.W1`…`W4`, `project`, `worker_cwd`.

## Assign work (M2)

```bash
# 1. Scaffold task file in the project
cd "$PROJECT"
bin/orchestrator-new-task.sh W2 "Short task title"

# 2. Send to worker pane
bin/orchestrator-dispatch.sh W2
# or custom message:
bin/orchestrator-dispatch.sh W2 "Read tasks/W2.md only; do not commit."
```

Manual alternative:

```bash
rex send -b 'BLOCK' "..." && rex send-key -b 'BLOCK' enter
```

## Monitor workers

```bash
rex capture -b 'BLOCK' --trim --unwrap | tail -80
# optional background:
bin/orchestrator-watch.sh
```

## Review and accept

```bash
git -C "$WORKTREE" diff
bin/orchestrator-accept.sh W2 "feat(scope): description"
# commit only: add --no-reset
rex do orchestrator_reset_worker worker=W2
```

## Rules

- One task per worker at a time.
- Do not implement worker tasks in the lead pane unless asked.
- Prefer git worktrees (`bin/orchestrator-worktrees.sh`).
