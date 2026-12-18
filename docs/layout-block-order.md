# Layout and block_id order

Rex `session.new_window` returns `block_ids` in **layout depth-first order** (each split: `before` subtree, then `after`).

## Default 4-worker grid

```text
+------------------+------------------------+
|                  |  W1  |  W3             |
|      Lead        +------+------+           |
|                  |  W2  |  W4             |
+------------------+------------------------+
```

`layout.lua` builds:

1. `horizontal(lead_ratio, lead, worker_grid)`
2. `worker_grid` = `horizontal(0.5, vertical(W1,W2), vertical(W3,W4))`

So `block_ids` indices are:

| Index | Pane |
|-------|------|
| 1 | lead |
| 2 | W1 |
| 3 | W2 |
| 4 | W3 |
| 5 | W4 |

`assign_block_ids` maps `block_ids[i+1]` → `workers[Wi]`.

## Changing layout

If you change `worker_grid` in `layout.lua`, update:

- `assign_block_ids` / `expected_block_labels`
- `tests/block_order_test.lua`
- This document
