---
name: rex-orchestrator-lead
description: Lead agent in a Rex 1+4 orchestrator tab—registry, dispatch workers via rex send, review, orchestrator-accept. Use when working in the lead (Claude Code) pane or when the user mentions Rex orchestrator.
---

Read `templates/CLAUDE-lead.md` from the rex-orchestrator repo (or project copy).

1. Load registry: `bin/orchestrator-registry.sh`
2. Assign: write `tasks/Wn.md`, `rex send` + `rex send-key enter` to worker block
3. Review: `git -C worktree diff`, `rex capture -b BLOCK --trim`
4. Accept: `bin/orchestrator-accept.sh Wn "message"`

Install skill: symlink this folder to `~/.agents/skills/rex-orchestrator-lead/`.

M2 helpers: `orchestrator-new-task.sh`, `orchestrator-dispatch.sh`, `orchestrator-watch.sh`.
