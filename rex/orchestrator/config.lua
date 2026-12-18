local cfg = require("orchestrator.defaults")
local ok, override = pcall(require, "orchestrator.local")
if ok and type(override) == "table" then
  for k, v in pairs(override) do
    cfg[k] = v
  end
end
require("orchestrator.commands").apply(cfg)
return cfg
