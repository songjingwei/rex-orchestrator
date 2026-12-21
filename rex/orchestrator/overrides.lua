-- Shallow copy cfg and apply one-off orchestrator_tab action args.
local commands = require("orchestrator.commands")

local M = {}

function M.shallow_copy(cfg)
  local c = {}
  for k, v in pairs(cfg) do
    c[k] = v
  end
  return c
end

function M.apply_tab_args(cfg, args)
  if args == nil then return cfg end
  local c = M.shallow_copy(cfg)

  if args.lead_binary and args.lead_binary ~= "" then c.lead_binary = args.lead_binary end
  if args.lead_model and args.lead_model ~= "" then c.lead_model = args.lead_model end
  if args.lead_agent and args.lead_agent ~= "" then c.lead_agent = args.lead_agent end
  if args.worker_binary and args.worker_binary ~= "" then c.worker_binary = args.worker_binary end
  if args.worker_model and args.worker_model ~= "" then c.worker_model = args.worker_model end

  c.lead_command = nil
  c.worker_command = nil
  c.worker_commands = nil
  c.worker_reset_commands = nil
  commands.apply(c)
  return c
end

return M
