local cfg = require("orchestrator.config")
local registry = require("orchestrator.registry")

local function resolve_registry_path(args)
  if args.registry and args.registry ~= "" then
    return args.registry
  end
  return registry.latest_path(cfg.registry_dir)
end

local function terminal_creator()
  return "com.superlogical.terminal"
end

local function send_worker_reset(session_id, block_id, reset_cmd)
  local creator = terminal_creator()
  local _, err = rex.block.call(creator, "write", {
    session_id = session_id,
    block_id   = block_id,
    data       = reset_cmd,
  })
  if err ~= nil then
    return nil, err
  end
  rex.sleep(0.15)
  local _, err2 = rex.block.call(creator, "write", {
    session_id = session_id,
    block_id   = block_id,
    data       = "\r",
  })
  if err2 ~= nil then
    return nil, err2
  end
  return true
end

rex.action{
  name        = "orchestrator_reset_worker",
  title       = "Reset orchestrator worker",
  description = "Clear a worker pane's context by sending its slash reset command (/new or /clear).",
  category    = "Orchestrator",
  keywords    = "worker reset clear new pi oi claude",
  args        = {
    worker   = "string",
    registry = "string?",
  },
  run         = function(ctx, args)
    local worker = args.worker
    if worker == nil or worker == "" then
      error("worker is required", 0)
    end

    local reg_path, perr = resolve_registry_path(args)
    if perr ~= nil then
      error(tostring(perr), 0)
    end

    local reg, rerr = registry.read(reg_path)
    if rerr ~= nil then
      error("registry: " .. tostring(rerr), 0)
    end

    local workers = reg.workers
    if type(workers) ~= "table" then
      error("registry has no workers map", 0)
    end

    local block_id = workers[worker]
    if block_id == nil or block_id == "" then
      error("unknown worker: " .. worker, 0)
    end

    local reset_cmds = reg.worker_reset_commands
    local reset_cmd = type(reset_cmds) == "table" and reset_cmds[worker] or nil
    if reset_cmd == nil or reset_cmd == "" then
      reset_cmd = reg.worker_reset_command
    end
    if reset_cmd == nil or reset_cmd == "" then
      local cmds = reg.worker_commands
      local cmd = type(cmds) == "table" and cmds[worker] or reg.worker_command
      reset_cmd = registry.worker_reset_command(cmd)
    end

    local session_id = reg.session_id or ctx.session_id
    if session_id == nil or session_id == "" then
      error("no session_id in registry or context", 0)
    end

    local _, serr = send_worker_reset(session_id, block_id, reset_cmd)
    if serr ~= nil then
      error(tostring(serr), 0)
    end

    return {
      worker   = worker,
      block_id = block_id,
      command  = reset_cmd,
      registry = reg_path,
    }
  end,
}

return true

