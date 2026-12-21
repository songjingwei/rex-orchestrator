local paths = require("orchestrator.paths")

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
  -- Appended to the Lead Claude Code system prompt so it knows its orchestrator role.
  lead_append_system_prompt = table.concat({
    "You are the Lead in a Rex 1+4 orchestrator tab: your pane is Lead and the worker panes W1-W4 are to your right.",
    "Follow the rex-orchestrator-lead skill; if it is not loaded, locate the rex-orchestrator repo (it contains",
    "bin/orchestrator-registry.sh) and read docs/AGENT-GUIDE.md sections 4-5.",
    "For every user request: plan, split into tasks/Wn.md, dispatch to workers with",
    "bin/orchestrator-dispatch.sh Wn, review their diffs, and commit with bin/orchestrator-accept.sh Wn.",
    "Do not implement worker tasks in this pane unless the user insists.",
  }, " "),

  -- Workers (implementation). Default for all panes; per-label overrides in workers.Wn.
  worker_binary = "pi",
  worker_model = nil,
  worker_agent = nil,
  worker_harness = nil,
  worker_extra_args = { "--no-session", "--approve" },
  worker_command = nil,
  -- Optional slash command to clear worker context (nil = auto: "/new" for pi/oi, "/clear" for claude).
  worker_reset_command = nil,

  -- Optional per-worker overrides: workers.W1 = { model = "...", binary = "pi", command = { ... } }
  workers = {},

  -- Leave nil so Rex names the tab (e.g. from the running agent/terminal); set a string to pin it.
  window_label = nil,
  lead_label = "Lead",
  registry_dir = paths.registry_dir(),
  default_project = paths.home_dir(),
  worker_cwd = {},
  terminal_flavor = "com.superlogical.terminal.shell",
  terminal_exit = { on_completion = false },
}
