local cfg = require("orchestrator.config")
local registry = require("orchestrator.registry")

local function resolve_registry_path(args)
  if args.registry and args.registry ~= "" then
    return args.registry
  end
  return registry.latest_path(cfg.registry_dir)
end

local function terminal_creator()
  return cfg.terminal_flavor or "com.superlogical.terminal.shell"
end

local function send_worker_reset(session_id, block_id, shell_line)
  local creator = terminal_creator()
  local _, err = rex.block.call(creator, "input", {
    session_id = session_id,
    block_id   = block_id,
    parts      = {
      { key = "ctrl+c" },
      { text = shell_line },
      { key = "enter" },
    },
  })
  if err ~= nil then
    return nil, err
  end
  return true
end

rex.action{
  name        = "orchestrator_reset_worker",
  title       = "Reset orchestrator worker",
  description = "Interrupt the worker pane (Ctrl+C) and re-run worker_reset_shell from the tab registry.",
  category    = "Orchestrator",
  keywords    = "worker reset pi oi interrupt",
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

    local shells = reg.worker_reset_shells
    local shell_line = type(shells) == "table" and shells[worker] or nil
    if shell_line == nil or shell_line == "" then
      shell_line = reg.worker_reset_shell
    end
    if shell_line == nil or shell_line == "" then
      local cmds = reg.worker_commands
      local cmd = type(cmds) == "table" and cmds[worker] or reg.worker_command
      local built, berr = registry.worker_reset_shell(cmd)
      if berr ~= nil then
        error("worker_reset_shell: " .. tostring(berr), 0)
      end
      shell_line = built
    end

    local session_id = reg.session_id or ctx.session_id
    if session_id == nil or session_id == "" then
      error("no session_id in registry or context", 0)
    end

    local _, serr = send_worker_reset(session_id, block_id, shell_line)
    if serr ~= nil then
      error(tostring(serr), 0)
    end

    return {
      worker   = worker,
      block_id = block_id,
      registry = reg_path,
    }
  end,
}

return true

