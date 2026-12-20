# Platforms (Windows, Linux, macOS)

Rex Orchestrator targets **any OS where Rex server runs** and where you use **claude** / **pi** (or your chosen binaries, e.g. `oi`) in panes.

## Supported systems

| OS | Rex | Install | `bin/*.sh` |
|----|-----|---------|------------|
| **macOS** | Rex.app + local server | `./bin/install.sh` | Native (bash/zsh) |
| **Linux** | Rex server | `./bin/install.sh` | Native bash |
| **Windows** | Rex for Windows + server | `bin\install.ps1` or Git Bash `install.sh` | Git Bash / WSL recommended for `.sh` |

## Paths (cross-platform)

| Purpose | Linux / macOS | Windows (default) |
|---------|---------------|-------------------|
| Rex `init.lua` | `$XDG_CONFIG_HOME/rex/init.lua` or `~/.config/rex/init.lua` | `%AppData%\rex\init.lua` |
| Orchestrator Lua | `…/rex/orchestrator/` (symlink or copy) | Same under `%AppData%\rex\` |
| `user.json` | `~/.config/rex-orchestrator/user.json` | `%USERPROFILE%\.config\rex-orchestrator\user.json` |
| Registry JSON | `~/.local/share/rex-orchestrator/registries/` | `%LOCALAPPDATA%\rex-orchestrator\registries\` |

Override with env vars: `REX_CONFIG_DIR`, `ORCHESTRATOR_CONFIG_DIR`, `REGISTRY_DIR`, `XDG_*`.

Lua modules use `rex/orchestrator/paths.lua` (no hard-coded `$HOME/Projects` on Windows).

## Windows install

**PowerShell** (from repo root):

```powershell
.\bin\install.ps1          # symlink, falls back to copy
.\bin\install.ps1 -Copy    # always copy
rex config reload
```

**Git Bash** (same as Linux/macOS):

```bash
./bin/install.sh --symlink
rex config reload
```

If symlink fails, enable **Developer Mode** (Settings → For developers) or use `-Copy`.

## Dependencies

- `rex` CLI on PATH (Rex install)
- `jq` — for `bin/orchestrator-*.sh` (Git for Windows / Linux package / `brew install jq`)
- `python3` — optional; used by `install.sh` uninstall snippet only
- Lead/worker CLIs you configure (`claude`, `pi`, `oi`, …) must exist on **that machine**

On Windows, install [jq for Windows](https://jqlang.org/) or use Git Bash bundled tools.

## Worker reset line

- Unix panes (bash): `exec pi --no-session --approve`
- Windows: restart command without `exec` prefix (`registry.lua` detects OS)

Use a Unix-like shell in Rex panes on Windows if you rely on `exec`.

## CI / line endings

Shell scripts use **LF** (see `.gitattributes`). Clone with `git config core.autocrlf input` on Windows if you edit scripts.

## Limitations

- `orchestrator-worktrees.sh` requires `git` (same on all platforms).
- `shellcheck` in CI runs on Ubuntu; run `./bin/orchestrator-selftest.sh` locally on your OS.
- Rex **config reload** must run on the **host that runs the Rex server** (not over SSH to a remote session only).
