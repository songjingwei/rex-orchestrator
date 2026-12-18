local M = {}

function M.ensure_dir(dir)
  -- rex.exec mkdir -p
  local r, err = rex.exec({ "mkdir", "-p", dir })
  if err ~= nil then
    return nil, err
  end
  return true
end

function M.path(registry_dir, window_id)
  local safe = window_id:gsub("[^%w%-_:]", "_")
  return registry_dir .. "/" .. safe .. ".json"
end

function M.worker_reset_shell(worker_command)
  if type(worker_command) ~= "table" or #worker_command == 0 then
    return nil, "worker_command must be a non-empty array"
  end
  return "exec " .. table.concat(worker_command, " ")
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
  local pipe = io.popen(string.format("ls -t %q/*.json 2>/dev/null | head -1", registry_dir))
  if pipe == nil then
    return nil, "ls failed"
  end
  local path = pipe:read("*l")
  pipe:close()
  if path == nil or path == "" then
    return nil, "no registry files"
  end
  return path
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
