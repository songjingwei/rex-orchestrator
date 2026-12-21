local M = {}

local function is_windows()
  return package.config:sub(1, 1) == "\\"
end

function M.ensure_dir(dir)
  dir = tostring(dir)
  if is_windows() then
    local esc = dir:gsub("'", "''")
    local _, err = rex.exec({
      "powershell", "-NoProfile", "-Command",
      "New-Item -ItemType Directory -Force -Path '" .. esc .. "' | Out-Null",
    })
    if err ~= nil then
      return nil, err
    end
    return true
  end
  local _, err = rex.exec({ "mkdir", "-p", dir })
  if err ~= nil then
    return nil, err
  end
  return true
end

-- List *.json in dir (no reliance on ls/find).
function M.list_json_files(dir)
  dir = tostring(dir)
  local files = {}
  local cmd
  if is_windows() then
    local esc = dir:gsub("'", "''")
    cmd = string.format(
      "powershell -NoProfile -Command " ..
        "\"Get-ChildItem -LiteralPath '%s' -Filter '*.json' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }\"",
      esc
    )
  else
    cmd = string.format("find %q -maxdepth 1 -type f -name '*.json' 2>/dev/null", dir)
  end
  local pipe = io.popen(cmd)
  if pipe == nil then
    return files
  end
  for line in pipe:lines() do
    line = line:gsub("^%s+", ""):gsub("%s+$", "")
    if line ~= "" then
      files[#files + 1] = line
    end
  end
  pipe:close()
  return files
end

function M.path(registry_dir, window_id)
  local safe = window_id:gsub("[^%w%-_:]", "_")
  return registry_dir .. "/" .. safe .. ".json"
end

function M.worker_reset_shell(worker_command)
  if type(worker_command) ~= "table" or #worker_command == 0 then
    return nil, "worker_command must be a non-empty array"
  end
  if is_windows() then
    return table.concat(worker_command, " ")
  end
  return "exec " .. table.concat(worker_command, " ")
end

function M.worker_reset_command(worker_command, explicit)
  if type(explicit) == "string" and explicit ~= "" then
    return explicit
  end
  local binary = type(worker_command) == "table" and worker_command[1] or nil
  if type(binary) == "string" then
    local base = binary:match("([^/\\]+)$") or binary
    if base == "claude" then
      return "/clear"
    end
  end
  return "/new"
end

function M.read(path)
  local f, ferr = io.open(path, "r")
  if f == nil then
    return nil, ferr or "open failed"
  end
  local body = f:read("*a")
  f:close()
  local data, jerr = rex.json.decode(body)
  if data == nil then
    return nil, jerr or "json decode failed"
  end
  return data
end

function M.latest_path(registry_dir)
  local files = M.list_json_files(registry_dir)
  if #files == 0 then
    return nil, "no registry files"
  end
  local best_path, best_time = nil, -1
  for _, path in ipairs(files) do
    local reg, err = M.read(path)
    if reg and type(reg.updated_at) == "number" and reg.updated_at > best_time then
      best_time = reg.updated_at
      best_path = path
    elseif reg and best_path == nil then
      best_path = path
    end
  end
  if best_path then
    return best_path
  end
  return files[1]
end

function M.write(registry_dir, window_id, data)
  M.ensure_dir(registry_dir)
  data.window_id = window_id
  data.updated_at = os.time()
  local path = M.path(registry_dir, window_id)
  local body = rex.json.encode(data, { indent = true })
  local f, ferr = io.open(path, "w")
  if f == nil then
    return nil, ferr or "open failed"
  end
  f:write(body)
  f:close()
  return path
end

return M
