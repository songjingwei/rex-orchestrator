return {
  worker_count = 4,
  worker_labels = { "W1", "W2", "W3", "W4" },
  lead_ratio = 0.32,

  -- Lead (decision / review). Set binary+model+agent, or override with lead_command array.
  lead_binary = "claude",
  lead_model = nil,
  lead_agent = nil,
  lead_harness = nil,
  lead_extra_args = { "--dangerously-skip-permissions" },
  lead_command = nil,

  -- Workers (implementation). Default for all panes; per-label overrides in workers.Wn.
  worker_binary = "oi",
  worker_model = nil,
  worker_agent = nil,
  worker_harness = nil,
  worker_extra_args = { "--no-save", "--yolo" },
  worker_command = nil,

  -- Optional per-worker overrides: workers.W1 = { model = "...", binary = "oi", command = { ... } }
  workers = {},

  window_label = "Orchestrator",
  lead_label = "Lead",
  registry_dir = os.getenv("HOME") .. "/.local/share/rex-orchestrator/registries",
  default_project = os.getenv("HOME") .. "/Projects",
  worker_cwd = {},
  terminal_flavor = "com.superlogical.terminal.shell",
  terminal_exit = { on_completion = false },
}
