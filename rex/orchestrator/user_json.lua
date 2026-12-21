-- Load ~/.config/rex-orchestrator/user.json into cfg (friendly config file).
local M = {}

function M.default_path()
  local paths = require("orchestrator.paths")
  return paths.join(paths.orchestrator_config_dir(), "user.json")
end

local function merge_role(cfg, role, t)
  if type(t) ~= "table" then return end
  local p = role .. "_"
  if t.binary then cfg[p .. "binary"] = t.binary end
  if t.model then cfg[p .. "model"] = t.model end
  if t.agent then cfg[p .. "agent"] = t.agent end
  if t.harness then cfg[p .. "harness"] = t.harness end
  if t.extra_args then cfg[p .. "extra_args"] = t.extra_args end
  if t.command then cfg[p .. "command"] = t.command end
  if t.reset_command then cfg[p .. "reset_command"] = t.reset_command end
end

function M.apply(cfg, path)
  path = path or M.default_path()
  local f = io.open(path, "r")
  if f == nil then
    return cfg
  end
  local body = f:read("*a")
  f:close()
  local data, err = rex.json.decode(body)
  if data == nil then
    return cfg, "decode: " .. tostring(err)
  end

  if data.default_project then cfg.default_project = data.default_project end
  if data.lead_ratio then cfg.lead_ratio = data.lead_ratio end
  if data.worker_cwd then cfg.worker_cwd = data.worker_cwd end

  merge_role(cfg, "lead", data.lead)
  merge_role(cfg, "worker", data.workers or data.worker)

  if type(data.workers_overrides) == "table" then
    cfg.workers = cfg.workers or {}
    for label, ov in pairs(data.workers_overrides) do
      cfg.workers[label] = ov
    end
  end

  return cfg
end

return M
