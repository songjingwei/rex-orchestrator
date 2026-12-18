# Registry JSON schema

Written to `~/.local/share/rex-orchestrator/registries/<window_id>.json` when you run `orchestrator_tab`.

| Field | Type | Description |
|-------|------|-------------|
| `window_id` | string | Rex window id |
| `session_id` | string | Rex session id |
| `project` | string | Lead and default worker cwd |
| `lead` | string | Block id for Claude Code |
| `workers` | object | Keys `W1`…`W4`, values are block ids |
| `worker_cwd` | object | Optional per-worker paths (from `local.lua`) |
| `lead_command` | array | Command argv for the lead pane (from config at tab creation) |
| `worker_command` | array | Command argv for worker panes (from config at tab creation) |
| `worker_reset_shell` | string | Shell line to restart a worker: `exec` + joined `worker_command`. Used by `orchestrator-accept.sh` and `orchestrator_reset_worker`. |
| `updated_at` | number | Unix time |

Bump semver on breaking changes if you fork this repo.
