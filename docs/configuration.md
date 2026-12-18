# Configuration — agents and models

Edit `~/.config/rex/orchestrator/local.lua`, then `rex config reload`.

Lead and workers can use **different programs** (Claude Code, oi, codex, …) and **different models**. Workers default together; optional `workers.W1` … `W4` overrides.

## Semantic fields (recommended)

| Lead | Workers |
|------|---------|
| `lead_binary` | `worker_binary` |
| `lead_model` | `worker_model` |
| `lead_agent` (Claude) | — |
| `lead_extra_args` | `worker_extra_args` |
| `lead_harness` optional | `worker_harness` optional |

Example:

```lua
return {
  lead_binary = "claude",
  lead_model = "sonnet",
  worker_binary = "oi",
  worker_model = "anthropic/claude-sonnet-4-6",
  worker_extra_args = { "--no-save" },
}
```

## Full argv

Non-empty `lead_command` / `worker_command` arrays are used as-is unless semantic fields force a rebuild (see `rex/orchestrator/commands.lua`).

## Per-worker

```lua
workers = {
  W2 = { model = "openai/gpt-5-mini" },
  W3 = { command = { "oi", "--no-save", "-m", "google/gemini-pro-latest" } },
},
```

Registry saves `worker_commands` and `worker_reset_shells` per label.

## Model flags

- **claude**: `--model`, `--agent`
- **oi**: `-m provider/model`

List oi models: `oi models`.
