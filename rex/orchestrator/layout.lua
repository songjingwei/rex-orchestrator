local commands = require("orchestrator.commands")
local M = {}

local function worker_block(cfg, label, cwd)
  local cmd = cfg.worker_commands and cfg.worker_commands[label]
    or commands.resolve_worker_command(cfg, label)
  return rex.layout.block{
    label   = label,
    flavor  = cfg.terminal_flavor,
    options = {
      cwd     = cwd,
      command = cmd,
      exit    = cfg.terminal_exit,
    },
  }
end

local function worker_grid(cfg, project)
  local labels = cfg.worker_labels
  local n = math.min(cfg.worker_count or 4, #labels)
  if n == 1 then
    local cwd = cfg.worker_cwd[labels[1]] or project
    return worker_block(cfg, labels[1], cwd)
  end
  if n == 2 then
    return rex.layout.vertical(0.5,
      worker_block(cfg, labels[1], cfg.worker_cwd[labels[1]] or project),
      worker_block(cfg, labels[2], cfg.worker_cwd[labels[2]] or project)
    )
  end
  -- 4 workers: 2x2
  local function wc(i)
    return cfg.worker_cwd[labels[i]] or project
  end
  return rex.layout.horizontal(0.5,
    rex.layout.vertical(0.5, worker_block(cfg, labels[1], wc(1)), worker_block(cfg, labels[2], wc(2))),
    rex.layout.vertical(0.5, worker_block(cfg, labels[3], wc(3)), worker_block(cfg, labels[4], wc(4)))
  )
end

function M.build(cfg, project)
  return rex.layout.horizontal(cfg.lead_ratio or 0.32,
    rex.layout.block{
      label   = cfg.lead_label or "Lead",
      flavor  = cfg.terminal_flavor,
      options = {
        cwd     = project,
        command = cfg.lead_command or commands.resolve_lead_command(cfg),
        exit    = cfg.terminal_exit,
      },
    },
    worker_grid(cfg, project)
  )
end

-- block_ids from new_window: lead first, then workers in label order (W1..Wn).
-- See docs/layout-block-order.md and tests/block_order_test.lua.
function M.expected_block_labels(cfg)
  local labels = cfg.worker_labels or {}
  local n = math.min(cfg.worker_count or 4, #labels)
  local order = { "lead" }
  for i = 1, n do
    order[#order + 1] = labels[i]
  end
  return order
end

function M.assign_block_ids(cfg, block_ids)
  local labels = cfg.worker_labels
  local n = math.min(cfg.worker_count or 4, #labels)
  local workers = {}
  for i = 1, n do
    workers[labels[i]] = block_ids[i + 1]
  end
  return {
    lead = block_ids[1],
    workers = workers,
  }
end

return M
