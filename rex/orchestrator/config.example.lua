-- Copy to config.lua (install.sh does this). Override any field.

return {
  worker_count = 4,
  worker_labels = { "W1", "W2", "W3", "W4" },

  -- Pane width share for lead (0–1)
  lead_ratio = 0.32,

  lead_command = { "claude" },
  worker_command = { "pi", "--no-session", "--approve" },

  -- Optional fixed tab name; leave nil so Rex / agent names the tab automatically.
  -- window_label = "Orchestrator",
  lead_label = "Lead",

  registry_dir = os.getenv("HOME") .. "/.local/share/rex-orchestrator/registries",

  -- Fallback cwd when project= is omitted and the current pane's cwd can't be read
  default_project = os.getenv("HOME") .. "/Projects",

  -- Optional per-worker cwd (e.g. git worktrees). Keys: W1..Wn. Unset workers use project.
  worker_cwd = {},

  terminal_flavor = "com.superlogical.terminal.shell",
  terminal_exit = { on_completion = false },
}
