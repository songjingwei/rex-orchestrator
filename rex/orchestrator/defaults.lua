return {
  worker_count = 4,
  worker_labels = { "W1", "W2", "W3", "W4" },
  lead_ratio = 0.32,
  lead_command = { "claude" },
  worker_command = { "oi", "--no-save" },
  window_label = "Orchestrator",
  lead_label = "Lead",
  registry_dir = os.getenv("HOME") .. "/.local/share/rex-orchestrator/registries",
  default_project = os.getenv("HOME") .. "/Projects",
  worker_cwd = {},
  terminal_flavor = "com.superlogical.terminal.shell",
  terminal_exit = { on_completion = false },
}
