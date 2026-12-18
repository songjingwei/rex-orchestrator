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
