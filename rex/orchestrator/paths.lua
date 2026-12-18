-- Cross-platform paths (Rex server may run on macOS, Linux, or Windows).
local M = {}

local function is_windows()
  return package.config:sub(1, 1) == "\\"
end

function M.home_dir()
  return os.getenv("HOME") or os.getenv("USERPROFILE") or ""
end

function M.join(...)
  local parts = { ... }
  local sep = is_windows() and "\\" or "/"
  local out = {}
  for _, p in ipairs(parts) do
    if p and p ~= "" then
      p = tostring(p):gsub("[\\/]+", sep)
      out[#out + 1] = p
    end
  end
  return table.concat(out, sep)
end

-- ~/.config/rex-orchestrator (user.json)
function M.orchestrator_config_dir()
  local base = os.getenv("ORCHESTRATOR_CONFIG_DIR")
  if base and base ~= "" then
    return base
  end
  local xdg = os.getenv("XDG_CONFIG_HOME")
  if xdg and xdg ~= "" then
    return M.join(xdg, "rex-orchestrator")
  end
  return M.join(M.home_dir(), ".config", "rex-orchestrator")
end

-- Registry JSON files
function M.registry_dir()
  local base = os.getenv("REGISTRY_DIR")
  if base and base ~= "" then
    return base
  end
  local xdg = os.getenv("XDG_DATA_HOME")
  if xdg and xdg ~= "" then
    return M.join(xdg, "rex-orchestrator", "registries")
  end
  if is_windows() then
    local localappdata = os.getenv("LOCALAPPDATA")
    if localappdata and localappdata ~= "" then
      return M.join(localappdata, "rex-orchestrator", "registries")
    end
  end
  return M.join(M.home_dir(), ".local", "share", "rex-orchestrator", "registries")
end

return M
