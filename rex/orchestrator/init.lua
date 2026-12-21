local cfg = require("orchestrator.config")
local layout = require("orchestrator.layout")
local registry = require("orchestrator.registry")
local overrides = require("orchestrator.overrides")

require("orchestrator.actions_reset")

-- cwd of the pane the action was invoked from (foreground process, then shell).
local function current_block_cwd(ctx)
  if type(ctx) ~= "table" then
    return nil
  end
  local session_id, block_id = ctx.session_id, ctx.block_id
  if type(session_id) ~= "string" or type(block_id) ~= "string" or block_id == "" then
    return nil
  end
  local ok, res = pcall(rex.block.call, "com.superlogical.terminal", "process", {
    session_id = session_id,
    block_id   = block_id,
  })
  if not ok or type(res) ~= "table" then
    return nil
  end
  local proc = res.foreground or res.child
  if type(proc) == "table" and type(proc.cwd) == "string" and proc.cwd ~= "" then
    return proc.cwd
  end
  return nil
end

-- project= arg > cwd of the current pane > cfg.default_project.
local function resolve_project(args, ctx)
  if args and args.project and args.project ~= "" then
    return args.project
  end
  local cwd = current_block_cwd(ctx)
  if cwd then
    return cwd
  end
  return cfg.default_project
end

rex.action{
  name        = "orchestrator_tab",
  title       = "New Orchestrator Tab (1 lead + workers)",
  description = "Open a tab with configured lead and worker agents (see local.lua). Defaults to the current pane's directory.",
  category    = "Orchestrator",
  keywords    = "agent claude pi oi layout tab",
  args        = {
    project       = "string?",
    lead_binary   = "string?",
    lead_model    = "string?",
    lead_agent    = "string?",
    worker_binary = "string?",
    worker_model  = "string?",
  },
  run         = function(ctx, args)
    local project = resolve_project(args, ctx)
    local tab_cfg = overrides.apply_tab_args(cfg, args)
    local win_opts = {
      session_id = ctx.session_id,
      layout     = layout.build(tab_cfg, project),
    }
    if type(tab_cfg.window_label) == "string" and tab_cfg.window_label ~= "" then
      win_opts.window_label = tab_cfg.window_label
    end
    local w, err = rex.session.new_window(win_opts)
    if err ~= nil then
      error(err, 0)
    end

    local ids = layout.assign_block_ids(tab_cfg, w.block_ids or {})
    local reset_shells = {}
    local reset_commands = {}
    local configured_resets = tab_cfg.worker_reset_commands or {}
    for label, cmd in pairs(tab_cfg.worker_commands or {}) do
      local shell, serr = registry.worker_reset_shell(cmd)
      if serr ~= nil then
        error("worker_reset_shell " .. label .. ": " .. tostring(serr), 0)
      end
      reset_shells[label] = shell
      reset_commands[label] = registry.worker_reset_command(cmd, configured_resets[label])
    end
    local first_label = tab_cfg.worker_labels and tab_cfg.worker_labels[1]
    local default_reset = reset_shells.W1 or (first_label and reset_shells[first_label])
    local default_reset_cmd = reset_commands.W1
      or (first_label and reset_commands[first_label])
      or "/new"

    local reg_path, rerr = registry.write(tab_cfg.registry_dir, w.window_id, {
      session_id            = ctx.session_id,
      project               = project,
      lead                  = ids.lead,
      workers               = ids.workers,
      worker_cwd            = tab_cfg.worker_cwd,
      lead_command          = tab_cfg.lead_command,
      worker_command        = tab_cfg.worker_command,
      worker_commands       = tab_cfg.worker_commands,
      worker_reset_command  = default_reset_cmd,
      worker_reset_commands = reset_commands,
      worker_reset_shell    = default_reset,
      worker_reset_shells   = reset_shells,
    })
    if rerr ~= nil then
      error("registry: " .. tostring(rerr), 0)
    end

    return {
      window_id    = w.window_id,
      block_ids    = w.block_ids,
      registry     = reg_path,
      lead         = ids.lead,
      workers      = ids.workers,
    }
  end,
}

return true
