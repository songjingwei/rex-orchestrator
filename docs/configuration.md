# Configuration — agents and models

**Easiest:** run the wizard (no Lua):

```bash
./bin/orchestrator-config.sh
rex config reload
```

Config file: `~/.config/rex-orchestrator/user.json` (JSON, created on install).

## Three ways (pick one)

| Way | When |
|-----|------|
| **`orchestrator-config.sh`** | First setup; quick binary/model changes |
| **`user.json`** | `orchestrator-config.sh edit` or your editor |
| **`local.lua`** | Advanced overrides (still works; wins over JSON) |
| **One-off tab** | Don’t save — pass args to `orchestrator_tab` |

### One-off (this tab only)

```bash
rex do orchestrator_tab project=/path/to/repo \
  lead_model=sonnet worker_model=anthropic/claude-sonnet-4-6
```

Optional: `lead_binary`, `lead_agent`, `worker_binary`.

### CLI helpers

```bash
orchestrator-config.sh show
orchestrator-config.sh set lead.model opus
orchestrator-config.sh set workers.model anthropic/claude-sonnet-4-6
```

## user.json shape

```json
{
  "default_project": "~/Desktop/My-Projects",
  "lead": { "binary": "claude", "model": "sonnet" },
  "workers": { "binary": "oi", "model": "anthropic/claude-sonnet-4-6", "extra_args": ["--no-save"] },
  "workers_overrides": {
    "W3": { "model": "openai/gpt-5-mini" }
  }
}
```

Merge order: **defaults → user.json → local.lua → commands.apply**.

## Semantic fields (local.lua only)

See previous sections in git history or `templates/local.lua.example` for `lead_binary`, `workers.Wn`, etc.

## Model flags

- **claude**: `--model`, `--agent`; default yolo: `--dangerously-skip-permissions` (in `extra_args`)
- **oi**: `-m provider/model`; default yolo: `--yolo` (with `--no-save` in defaults)

To disable: remove those entries from `user.json` `extra_args` or `local.lua` `lead_extra_args` / `worker_extra_args`, then `rex config reload`.
