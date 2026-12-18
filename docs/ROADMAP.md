# Implementation roadmap

## Milestone 1 — Usable install & ops (current sprint)

| ID | Item | Owner | Status |
|----|------|-------|--------|
| M1-1 | Registry stores `worker_command` / `lead_command` at tab creation | W2 | done |
| M1-2 | `orchestrator-accept.sh` uses registry commands + `--no-reset` | W1 | done |
| M1-3 | `orchestrator-registry.sh` supports `--list` and explicit window id | W1 | done |
| M1-4 | Rex action `orchestrator_reset_worker` (worker label arg) | W2 | done |
| M1-5 | `CHANGELOG.md` + README link to ROADMAP | lead | done |

## Milestone 2 — Lead ergonomics

- `tasks/` template generator in `bin/orchestrator-new-task.sh Wn title`
- Optional `rex.on` watch script for worker DONE lines
- Mac `cmd+t` install note validated in INSTALL.md

## Milestone 3 — Quality

- shellcheck in CI green on all bin scripts
- Unit test for layout block_id order (Lua or doc test)
- `orchestrator_accept` shell reads `worker_reset_cmd` from registry

## Acceptance (lead)

- `rex config check` passes
- New tab produces valid registry with commands echo config
- `./bin/orchestrator-registry.sh --list` works
- `orchestrator-accept.sh W1 'msg' --no-reset` commits without rex send when registry missing block (fail gracefully)
