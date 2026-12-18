# Publishing to GitHub

## Repo shape

This repository is **standalone**: consumers clone it and run `bin/install.sh`. Rex does not load from GitHub directly.

## Checklist

1. Create a public repo (e.g. `rex-orchestrator`).
2. Replace `YOUR_USER` in `README.md` and `rex/init-snippet.lua`.
3. Push; add topics: `rex`, `claude-code`, `ai-agents`, `terminal`.
4. Optional: GitHub Release zip for users who do not want to clone.

## What users install

| Stays in repo (symlink) | Lands on machine |
|-------------------------|------------------|
| `rex/orchestrator/*.lua` | `~/.config/rex/orchestrator/` |
| `rex/init-snippet.lua` | appended to `~/.config/rex/init.lua` |
| `bin/*` | stays in clone; add to `PATH` or call by path |
| `templates/*` | copy into projects manually |
| `skills/*` | copy/link to `~/.agents/skills/` |

## Not a Rex plugin

Document clearly: this is a **config module + scripts**. No `rex plugin install`.

## Versioning

Tag when you change:

- `block_ids` layout order
- registry fields
- default commands

## CI (optional)

```yaml
# .github/workflows/lint.yml
on: [push, pull_request]
jobs:
  shellcheck:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: shellcheck bin/*.sh
```

`rex config check` must run on a machine with Rex installed; skip in CI or use a self-hosted runner.
