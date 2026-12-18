# Changelog

## Unreleased

### Agent 文档

### Cross-platform

- Windows: `bin/install.ps1`, path helpers, portable registry listing (see `docs/PLATFORMS.md`)
- `rex/orchestrator/paths.lua`, `bin/lib/paths.sh`

- [docs/AGENT-GUIDE.md](docs/AGENT-GUIDE.md) — Lead / Worker / 安装 Agent 教程
- `skills/rex-orchestrator-worker`; Lead skill 指向 AGENT-GUIDE

### Agents and models

- `lead_*` / `worker_*` semantic config; `workers.Wn` per-pane overrides (`commands.lua`).
- **Easier setup:** `user.json` + `bin/orchestrator-config.sh` wizard; one-off `orchestrator_tab` args.
- Registry: `worker_commands`, `worker_reset_shells`; accept/reset use per worker.
- [docs/configuration.md](docs/configuration.md).

### Milestone 2

- `orchestrator-new-task.sh` — scaffold `tasks/Wn.md` from `templates/task.md.stub`.
- `orchestrator-dispatch.sh` — `rex send` default task prompt to a worker block.
- `orchestrator-watch.sh` / `rex/orchestrator/watch.lua` — poll panes for `DONE`, notify lead.
- INSTALL.md — Rex for Mac **Cmd+T** binding steps expanded.

### Milestone 3

- CI: shellcheck all `bin/*.sh`; `tests/test_block_order.py` layout order mirror.
- `docs/layout-block-order.md`, `layout.expected_block_labels`, Lua test `tests/block_order_test.lua`.
- `bin/orchestrator-selftest.sh` local gate (rex optional).
### Milestone 1

- **M1-1** Registry stores `lead_command`, `worker_command`, and `worker_reset_shell` when `orchestrator_tab` creates a tab.
- **M1-2** `orchestrator-accept.sh` uses registry commands and supports `--no-reset`.
- **M1-3** `orchestrator-registry.sh` supports `--list` and explicit window id lookup.
- **M1-4** Rex action `orchestrator_reset_worker` resets a worker pane via registry `worker_reset_shell`.
- **M1-5** `CHANGELOG.md` and README link to `docs/ROADMAP.md`.

