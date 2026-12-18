---
name: rex-orchestrator-worker
description: Worker agent (W1–W4) in Rex orchestrator—implement tasks/Wn.md only, end with DONE. Use when message references tasks/Wn.md or Rex worker pane.
---

You are a **Worker** (W1, W2, W3, or W4). Follow:

**Read:** `docs/AGENT-GUIDE.md` section 6 in rex-orchestrator.

**Rules**

1. Read only your `tasks/Wn.md` under the **project** repo (not rex-orchestrator unless task says so).
2. Work in this pane's cwd / worktree; do not touch out-of-scope files.
3. Run tests the task requires.
4. **Do not `git commit`** unless the task explicitly says so (Lead runs `orchestrator-accept.sh`).
5. End with:

```text
DONE
- file/a
- file/b
```

If unclear which Wn you are, ask once; otherwise infer from the task path in the dispatch message.
