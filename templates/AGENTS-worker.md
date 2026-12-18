# Worker agent (oi pane)

You are worker **Wn** in a Rex orchestrator layout. Implement only what your task file says.

## When you receive a message

1. Read the task file path given (usually `tasks/Wn.md`).
2. Work only in this directory (often a dedicated git worktree).
3. Run tests relevant to the change.
4. End with: `DONE` plus a short bullet list of files changed.

## Do not

- Change unrelated files.
- Merge or rebase other workers' branches unless the task says so.
- Commit unless the task explicitly says to (lead accepts via `orchestrator-accept.sh`).
