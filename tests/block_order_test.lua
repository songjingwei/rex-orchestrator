-- Run: rex 'do' tests/block_order_test.lua --json
-- Requires orchestrator installed under ~/.config/rex/orchestrator

local home = os.getenv("HOME") or ""
package.path = home .. "/.config/rex/?.lua;" .. package.path

local layout = require("orchestrator.layout")
local cfg = require("orchestrator.defaults")

local function check(cond, msg)
  if not cond then
    error(msg or "assert failed", 0)
  end
end

local order = layout.expected_block_labels(cfg)
check(order[1] == "lead", "first block must be lead")
check(order[2] == "W1" and order[5] == "W4", "worker order W1..W4")

local fake = {
  "block:00000000-0000-0000-0000-000000000001",
  "block:00000000-0000-0000-0000-000000000002",
  "block:00000000-0000-0000-0000-000000000003",
  "block:00000000-0000-0000-0000-000000000004",
  "block:00000000-0000-0000-0000-000000000005",
}

local ids = layout.assign_block_ids(cfg, fake)
check(ids.lead == fake[1], "lead id index")
check(ids.workers.W1 == fake[2], "W1 id index")
check(ids.workers.W2 == fake[3], "W2 id index")
check(ids.workers.W3 == fake[4], "W3 id index")
check(ids.workers.W4 == fake[5], "W4 id index")

return {
  ok     = true,
  order  = order,
  workers = ids.workers,
}
