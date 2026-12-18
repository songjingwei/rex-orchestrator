---
name: rex-orchestrator-lead
description: Lead agent in Rex 1+4 orchestrator—registry, tasks, dispatch, review, orchestrator-accept. Use in the lead pane or when user mentions Rex orchestrator / W1-W4 workers.
---

You are the **Lead**. Follow the canonical playbook:

**Read first:** `docs/AGENT-GUIDE.md` in the rex-orchestrator repo (sections 4–5).

**Quick loop**

1. `$ORCH/bin/orchestrator-registry.sh` → `project`, `workers.Wn`
2. `$ORCH/bin/orchestrator-new-task.sh Wn "title"` in `project`
3. Edit `tasks/Wn.md` with clear acceptance criteria
4. `$ORCH/bin/orchestrator-dispatch.sh Wn`
5. `rex capture -b BLOCK --trim` or wait for **DONE**
6. `git diff` in worktree → `$ORCH/bin/orchestrator-accept.sh Wn "commit message"`

**Do not** implement worker tasks in the lead pane unless the user insists.

**$ORCH** = clone path of rex-orchestrator (ask user or search for `bin/orchestrator-registry.sh`).
