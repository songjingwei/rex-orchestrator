# Rex Orchestrator

One-command Rex layout for **multi-agent development**: one **lead** pane (Claude Code) and four **worker** panes (pi), plus conventions for dispatch, review, commit, and resetting worker context.

This is **not** a Rex "plugin" (Rex has no plugin store). It is a **small Rex config module** (`init.lua` + Lua) you install under `~/.config/rex/`, with optional Agent skills and shell helpers.

## What you get

| Piece | Role |
|-------|------|
| `rex/orchestrator/*.lua` | Rex actions: new 1+4 tab, worker reset, registry of pane IDs |
| `templates/CLAUDE-lead.md` | Paste into project `CLAUDE.md` for the lead agent |
| `templates/AGENTS-worker.md` | Worker 短约定（详见 AGENT-GUIDE） |
| `bin/orchestrator-*` | New task, dispatch, watch, worktrees, accept |
| `skills/rex-orchestrator-lead/` | Lead Agent Skill（链到 `~/.agents/skills/`） |
| `skills/rex-orchestrator-worker/` | Worker Agent Skill |
| **[docs/AGENT-GUIDE.md](docs/AGENT-GUIDE.md)** | **面向 Agent 的完整教程（推荐首选）** |

## Requirements

- [Rex](https://www.superlogical.com/rex/) (`rex` CLI, server running locally)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (`claude` on `PATH`) for the lead pane
- [pi](https://github.com/earendil-works/pi) (or another worker CLI such as oi) on `PATH`
- `jq` for install script and registry lookup (recommended)

Configure agents: run **`./bin/orchestrator-config.sh`** or edit `~/.config/rex-orchestrator/user.json` ([docs/configuration.md](docs/configuration.md)). Optional: `local.lua` for advanced overrides.

Run local checks: `./bin/orchestrator-selftest.sh`. See [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/publishing.md](docs/publishing.md).

## Install

**Platforms:** [docs/PLATFORMS.md](docs/PLATFORMS.md) (Windows / Linux / macOS)

**[Full install guide (中文)](docs/INSTALL.md)**

**macOS / Linux:**

```bash
git clone https://github.com/songjingwei/rex-orchestrator.git
cd rex-orchestrator
./bin/install.sh
rex config reload
```

**Windows (PowerShell):**

```powershell
.\bin\install.ps1
rex config reload
```

By default the installer **symlinks** this repo’s `rex/orchestrator` into `~/.config/rex/orchestrator` and appends a few lines to `~/.config/rex/init.lua` (idempotent marker). Use `./bin/install.sh --copy` to copy files instead of symlinking.

**New orchestrator tab**

- Key: `Ctrl+b` then `c` (replaces default empty tab if you use the bundled key binding)
- CLI: `rex do orchestrator_tab project=/path/to/repo`
- Optional: bind Rex for Mac **New Tab** to action `orchestrator_tab` in the command palette

## Workflow (summary)

1. Open a project session in Rex, run **New Orchestrator Tab**.
2. Registry file is written under `~/.local/share/rex-orchestrator/registries/<window_id>.json` with `lead` + `W1`–`W4` block IDs.
3. (Recommended) Create four git worktrees: `./bin/orchestrator-worktrees.sh /path/to/repo` and set paths in `local.lua`.
4. Lead: `orchestrator-new-task.sh Wn "title"` then `orchestrator-dispatch.sh Wn` (see `templates/CLAUDE-lead.md`).
5. Optional: `./bin/orchestrator-watch.sh` in another pane for DONE notifications.
6. After review: `./bin/orchestrator-accept.sh W2 "feat: ..."`.

## Configuration

| File | Purpose |
|------|---------|
| `orchestrator/defaults.lua` | Shipped defaults (edit in repo if you maintain a fork) |
| `orchestrator/local.lua` | **Your machine** — paths, `worker_cwd`, commands (not committed if you only symlink) |

Example `local.lua`:

```lua
return {
  default_project = "/Users/you/src/my-app",
  worker_cwd = {
    W1 = "/Users/you/src/my-app-w1",
    -- ...
  },
}
```

After editing: `rex config reload`.

## Uninstall

```bash
./bin/install.sh --uninstall
rex config reload
```

Removes the symlink/copy and the marked block from `init.lua`. Registry files under `~/.local/share/rex-orchestrator/` are left in place unless you delete them.

## Publish your fork

1. Replace `songjingwei` in this README and in `package.json` if you add one.
2. Add a LICENSE (MIT included).
3. Tag releases when you change layout or registry format (`docs/registry-schema.md`).

## License

MIT — see [LICENSE](LICENSE).
