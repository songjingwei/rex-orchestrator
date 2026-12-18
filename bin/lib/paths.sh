# shellcheck shell=bash
# Shared path helpers for bin/*.sh (macOS, Linux, Git Bash on Windows).
# shellcheck disable=SC2034

orch_home_dir() {
  if [ -n "${HOME:-}" ]; then
    printf '%s' "$HOME"
  elif [ -n "${USERPROFILE:-}" ]; then
    printf '%s' "$USERPROFILE"
  else
    printf '%s' "$(cd ~ && pwd)"
  fi
}

orch_config_dir() {
  if [ -n "${ORCHESTRATOR_CONFIG_DIR:-}" ]; then
    printf '%s' "$ORCHESTRATOR_CONFIG_DIR"
    return
  fi
  printf '%s/rex-orchestrator' "${XDG_CONFIG_HOME:-$(orch_home_dir)/.config}"
}

orch_registry_dir() {
  if [ -n "${REGISTRY_DIR:-}" ]; then
    printf '%s' "$REGISTRY_DIR"
    return
  fi
  if [ -n "${LOCALAPPDATA:-}" ] && [ -z "${XDG_DATA_HOME:-}" ]; then
    printf '%s/rex-orchestrator/registries' "$LOCALAPPDATA"
    return
  fi
  printf '%s/rex-orchestrator/registries' "${XDG_DATA_HOME:-$(orch_home_dir)/.local/share}"
}

rex_config_dir() {
  if [ -n "${REX_CONFIG_DIR:-}" ]; then
    printf '%s' "$REX_CONFIG_DIR"
    return
  fi
  if [ -n "${APPDATA:-}" ] && [ -d "${APPDATA}/rex" ]; then
    printf '%s/rex' "$APPDATA"
    return
  fi
  printf '%s/rex' "${XDG_CONFIG_HOME:-$(orch_home_dir)/.config}"
}
