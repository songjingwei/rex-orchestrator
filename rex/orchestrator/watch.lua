-- Poll worker terminals for DONE; ping the lead pane once per worker completion.
local cfg = require("orchestrator.config")
local registry = require("orchestrator.registry")

local INTERVAL = tonumber(rex.args.interval) or 8
local terminal = cfg.terminal_flavor or "com.superlogical.terminal.shell"
local notified = {}

local function has_done(text)
  return text and (text:match("%f[%a]DONE%f[%A]") or text:match("%*DONE%*"))
end

local function tail_capture(session_id, block_id)
  local result, err = rex.block.call(terminal, "format", {
    session_id = session_id,
    block_id   = block_id,
    format     = "text",
    trim       = true,
  })
  if err ~= nil or result == nil then
    return nil
  end
  local text = result.text or result.screen
  if type(text) ~= "string" then
    return nil
  end
  if #text > 4000 then
    text = text:sub(-4000)
  end
  return text
end

local function notify_lead(session_id, lead, label)
  local msg = string.format(
    "[orchestrator] %s reported DONE - review tasks/%s.md",
    label, label
  )
  rex.block.call(terminal, "input", {
    session_id = session_id,
    block_id   = lead,
    parts      = {
      { text = msg },
      { key  = "enter" },
    },
  })
  rex.log(msg)
end

local function check_registry(path)
  local reg, rerr = registry.read(path)
  if rerr ~= nil or reg == nil then
    return
  end
  local session_id = reg.session_id
  local lead = reg.lead
  local workers = reg.workers
  if type(workers) ~= "table" or lead == nil or session_id == nil then
    return
  end

  for label, block_id in pairs(workers) do
    local key = path .. ":" .. label
    if not notified[key] then
      local text = tail_capture(session_id, block_id)
      if has_done(text) then
        notified[key] = true
        notify_lead(session_id, lead, label)
      end
    end
  end
end

local function tick()
  local dir = cfg.registry_dir
  local pipe = io.popen(string.format("ls %q/*.json 2>/dev/null", dir))
  if pipe then
    for path in pipe:lines() do
      check_registry(path)
    end
    pipe:close()
  end
  rex.after(INTERVAL, tick)
end

rex.log(string.format("orchestrator watch: every %ss, registries in %s", INTERVAL, cfg.registry_dir))
tick()
