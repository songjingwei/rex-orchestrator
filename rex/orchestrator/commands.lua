-- Resolve lead/worker argv from cfg (explicit command wins over binary+model+agent).
local M = {}

local function is_array(t)
  return type(t) == "table" and (#t > 0 or next(t) == nil)
end

local function append_args(argv, extra)
  if type(extra) ~= "table" then
    return
  end
  for i = 1, #extra do
    argv[#argv + 1] = extra[i]
  end
end

-- harness: "claude" | "oi" | "pi" | nil (infer from binary name)
function M.infer_harness(binary, harness)
  if harness == "claude" or harness == "oi" or harness == "pi" then
    return harness
  end
  if type(binary) ~= "string" then
    return "generic"
  end
  local base = binary:match("([^/]+)$") or binary
  if base == "claude" then
    return "claude"
  end
  if base == "oi" then
    return "oi"
  end
  if base == "pi" then
    return "pi"
  end
  return "generic"
end

function M.build_argv(opts)
  if opts.command and is_array(opts.command) and #opts.command > 0 then
    return opts.command
  end

  local binary = opts.binary or "sh"
  local argv = { binary }
  local harness = M.infer_harness(binary, opts.harness)

  if opts.model and opts.model ~= "" then
    if harness == "claude" then
      argv[#argv + 1] = "--model"
      argv[#argv + 1] = opts.model
    elseif harness == "oi" then
      argv[#argv + 1] = "-m"
      argv[#argv + 1] = opts.model
    else
      argv[#argv + 1] = "--model"
      argv[#argv + 1] = opts.model
    end
  end

  if opts.agent and opts.agent ~= "" and harness == "claude" then
    argv[#argv + 1] = "--agent"
    argv[#argv + 1] = opts.agent
  end

  if opts.append_system_prompt and opts.append_system_prompt ~= "" and harness == "claude" then
    argv[#argv + 1] = "--append-system-prompt"
    argv[#argv + 1] = opts.append_system_prompt
  end

  append_args(argv, opts.extra_args)
  return argv
end

local function role_defaults(cfg, role)
  local prefix = role .. "_"
  return {
    binary     = cfg[prefix .. "binary"],
    model      = cfg[prefix .. "model"],
    agent      = cfg[prefix .. "agent"],
    harness    = cfg[prefix .. "harness"],
    extra_args = cfg[prefix .. "extra_args"],
    command    = cfg[prefix .. "command"],
    append_system_prompt = cfg[prefix .. "append_system_prompt"],
  }
end

function M.resolve_lead_command(cfg)
  return M.build_argv(role_defaults(cfg, "lead"))
end

function M.resolve_worker_command(cfg, label)
  local overrides = cfg.workers
  local o = type(overrides) == "table" and overrides[label] or nil
  if type(o) == "table" and o.command and is_array(o.command) and #o.command > 0 then
    return o.command
  end

  local opts = role_defaults(cfg, "worker")
  if type(o) == "table" then
    if o.binary then opts.binary = o.binary end
    if o.model then opts.model = o.model end
    if o.agent then opts.agent = o.agent end
    if o.harness then opts.harness = o.harness end
    if o.extra_args then opts.extra_args = o.extra_args end
  end
  return M.build_argv(opts)
end

function M.resolve_all_worker_commands(cfg)
  local labels = cfg.worker_labels or {}
  local n = math.min(cfg.worker_count or 4, #labels)
  local map = {}
  for i = 1, n do
    local label = labels[i]
    map[label] = M.resolve_worker_command(cfg, label)
  end
  return map
end

-- Default in-agent slash command to clear context without killing the process.
function M.default_reset_command(binary, harness)
  local h = M.infer_harness(binary, harness)
  if h == "claude" then
    return "/clear"
  end
  return "/new"
end

function M.resolve_worker_reset_command(cfg, label, resolved_cmd)
  local overrides = cfg.workers
  local o = type(overrides) == "table" and overrides[label] or nil
  if type(o) == "table" and type(o.reset_command) == "string" and o.reset_command ~= "" then
    return o.reset_command
  end
  if type(cfg.worker_reset_command) == "string" and cfg.worker_reset_command ~= "" then
    return cfg.worker_reset_command
  end
  local binary = (type(resolved_cmd) == "table" and resolved_cmd[1])
    or (type(o) == "table" and o.binary)
    or cfg.worker_binary
  local harness = (type(o) == "table" and o.harness) or cfg.worker_harness
  return M.default_reset_command(binary, harness)
end

function M.resolve_all_worker_reset_commands(cfg)
  local labels = cfg.worker_labels or {}
  local n = math.min(cfg.worker_count or 4, #labels)
  local cmds = cfg.worker_commands or {}
  local map = {}
  for i = 1, n do
    local label = labels[i]
    map[label] = M.resolve_worker_reset_command(cfg, label, cmds[label])
  end
  return map
end

-- Mutates cfg: lead_command, worker_command (default), worker_commands, worker_reset_commands.
function M.apply(cfg)
  local semantic_lead = cfg.lead_binary
    or (cfg.lead_model and cfg.lead_model ~= "")
    or (cfg.lead_agent and cfg.lead_agent ~= "")
    or (type(cfg.lead_extra_args) == "table" and #cfg.lead_extra_args > 0)
  if semantic_lead or cfg.lead_command == nil or #cfg.lead_command == 0 then
    cfg.lead_command = M.resolve_lead_command(cfg)
  end

  local semantic_worker = cfg.worker_binary
    or (cfg.worker_model and cfg.worker_model ~= "")
    or (type(cfg.workers) == "table" and next(cfg.workers) ~= nil)
  if semantic_worker or cfg.worker_command == nil or #cfg.worker_command == 0 then
    cfg.worker_commands = M.resolve_all_worker_commands(cfg)
  else
    local labels = cfg.worker_labels or {}
    local n = math.min(cfg.worker_count or 4, #labels)
    cfg.worker_commands = {}
    for i = 1, n do
      cfg.worker_commands[labels[i]] = cfg.worker_command
    end
  end

  local labels = cfg.worker_labels or {}
  if labels[1] then
    cfg.worker_command = cfg.worker_commands[labels[1]]
  else
    cfg.worker_command = M.resolve_worker_command(cfg, "W1")
  end

  cfg.worker_reset_commands = M.resolve_all_worker_reset_commands(cfg)
  return cfg
end

return M
