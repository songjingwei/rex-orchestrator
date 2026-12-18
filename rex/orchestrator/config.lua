local defaults = require("orchestrator.defaults")
local user_json = require("orchestrator.user_json")
local commands = require("orchestrator.commands")

local function shallow_merge(base, override)
  if type(override) ~= "table" then return base end
  for k, v in pairs(override) do
    base[k] = v
  end
  return base
end

local cfg = {}
for k, v in pairs(defaults) do
  cfg[k] = v
end

user_json.apply(cfg)
-- invalid user.json is ignored (fix with orchestrator-config.sh show)

local ok, local_cfg = pcall(require, "orchestrator.local")
if ok and type(local_cfg) == "table" then
  shallow_merge(cfg, local_cfg)
end

commands.apply(cfg)
return cfg
