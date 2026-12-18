# AGENTS.md

This repo is **infrastructure**, not an application to build.

## Layout

- `rex/orchestrator/` — Lua loaded by Rex `require("orchestrator")`
- `bin/install.sh` — install/uninstall into `~/.config/rex`
- `templates/` — copy into user projects or `local.lua`
- `docs/` — registry schema and GitHub publishing notes

## When editing

- Run `rex config check` after Lua changes (on a host with Rex).
- Run `./bin/orchestrator-selftest.sh` before pushing.
- Keep `assign_block_ids` in sync with `layout.lua` traversal order (`docs/layout-block-order.md`).
- Do not break the install marker in `rex/init-snippet.lua` without updating `install.sh`.
