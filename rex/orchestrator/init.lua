local cfg = require("orchestrator.config")
local layout = require("orchestrator.layout")
local registry = require("orchestrator.registry")

require("orchestrator.actions_reset")

local function resolve_project(args)
  if args and args.project and args.project ~= "" then
    return args.project
  end
  return cfg.default_project
end

rex.action{
  name        = "orchestrator_tab",
  title       = "New Orchestrator Tab (1 lead + workers)",
  description = "Open a tab with Claude Code on the left and oi workers on the right.",
  category    = "Orchestrator",
  keywords    = "agent claude oi layout tab",
  args        = { project = "string?" },
  run         = function(ctx, args)
    local project = resolve_project(args)
    local w, err = rex.session.new_window{
      session_id   = ctx.session_id,
      window_label = cfg.window_label,
      layout       = layout.build(cfg, project),
    }
    if err ~= nil then
      error(err, 0)
    end

    local ids = layout.assign_block_ids(cfg, w.block_ids or {})
    local reset_shell, serr = registry.worker_reset_shell(cfg.worker_command)
    if serr ~= nil then
      error("worker_reset_shell: " .. tostring(serr), 0)
    end

    local reg_path, rerr = registry.write(cfg.registry_dir, w.window_id, {
      session_id         = ctx.session_id,
      project            = project,
      lead               = ids.lead,
      workers            = ids.workers,
      worker_cwd         = cfg.worker_cwd,
      lead_command       = cfg.lead_command,
      worker_command     = cfg.worker_command,
      worker_reset_shell = reset_shell,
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
