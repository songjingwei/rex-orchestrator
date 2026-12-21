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
  "workers": { "binary": "pi", "model": "anthropic/claude-sonnet-4-6", "extra_args": ["--no-session", "--approve"] },
  "workers_overrides": {
    "W3": { "model": "openai/gpt-5-mini" }
  }
}
```

Merge order: **defaults → user.json → local.lua → commands.apply**.

`default_project` is only a fallback: `orchestrator_tab` uses `project=` if given, otherwise the cwd of the pane it was invoked from (via the terminal `process` method), and falls back to `default_project` only when that cwd can't be read.

## Semantic fields (local.lua only)

See previous sections in git history or `templates/local.lua.example` for `lead_binary`, `workers.Wn`, etc.

## Model flags & context reset

- **claude**: `--model`, `--agent`; default yolo: `--dangerously-skip-permissions` (in `extra_args`); reset command: `/clear`. Lead 还会通过 `lead_append_system_prompt` 追加 `--append-system-prompt`，告诉 Claude Code 自己是编排器 Lead。
- **pi**: `--model provider/model`; default: `--no-session` `--approve`（pi 默认不逐条询问工具权限）; reset command: `/new`
- **oi**: `-m provider/model`; yolo 参数为 `--yolo`（配合 `--no-save`），reset command: `/new`；如需改回：`"binary": "oi", "extra_args": ["--no-save", "--yolo"]`

如需自定义清空上下文命令，可在 `user.json` 的 `workers.reset_command` 或 `local.lua` 的 `worker_reset_command` / `workers.Wn.reset_command` 中覆盖。

To disable: remove those entries from `user.json` `extra_args` or `local.lua` `lead_extra_args` / `worker_extra_args`, then `rex config reload`.
