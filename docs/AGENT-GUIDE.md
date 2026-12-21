# Rex Orchestrator — Agent 教程

> **读者**：运行在 Rex 编排布局里的 **Lead Agent**、**Worker Agent（W1–W4）**，以及帮用户安装/排错的其他 Agent。  
> **人类用户**：把本文链接放进 Skill、`CLAUDE.md` 或项目 `AGENTS.md`，让 Agent 按此操作。

Rex Orchestrator 不是 Rex 商店插件，而是：`~/.config/rex/orchestrator/` 的 Lua 模块 + `bin/orchestrator-*` 脚本 + 本教程。

---

## 1. 系统长什么样

```text
┌─────────────────────────────────────────────────────────┐
│ Rex Session（一个项目/一次开发上下文）                    │
│  Tab: Orchestrator                                       │
│  ┌──────────────┬────────────────────────────────────────┐ │
│  │ Lead         │ W1 │ W3                               │ │
│  │ (决策/验收)  ├────┼────                              │ │
│  │              │ W2 │ W4                               │ │
│  └──────────────┴────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

- **Lead**：拆任务、写 `tasks/Wn.md`、派活、review、`orchestrator-accept` 提交。  
- **Worker**：只读自己的 `tasks/Wn.md`，改代码，**不要擅自 commit**（除非任务明确允许），结束时输出 **`DONE`** + 改动文件列表。  
- **Registry**：每次 `orchestrator_tab` 会写 JSON，记录每个窗格的 `block_id`，供 `dispatch` / `accept` 使用。

默认程序（可被 `user.json` 覆盖）：

| 角色 | 默认 binary | 默认「yolo」参数 |
|------|-------------|------------------|
| Lead | `claude` | `--dangerously-skip-permissions` |
| Worker | `pi` | `--no-session` `--approve` |

> Worker 默认已从 `oi` 改为 `pi`（pi 默认不逐条询问工具权限，`--approve` 信任项目本地资源，`--no-session` 不保存会话）。仍可在 `user.json` / `local.lua` 里改回 `oi`（`--no-save --yolo`）。

---

## 2. 路径与配置（Agent 必记）

| 路径 | 含义 |
|------|------|
| 仓库克隆目录 | 例如 `~/Desktop/My-Projects/rex-orchestrator`（下文称 `$ORCH`） |
| `$ORCH/bin/*` | 所有编排脚本 |
| `~/.config/rex-orchestrator/user.json` | 用户友好的 JSON 配置（binary / model / extra_args） |
| `~/.config/rex/orchestrator/local.lua` | 高级 Lua 覆盖（可选，优先级高于 JSON） |
| `~/.local/share/rex-orchestrator/registries/*.json` | 每个 Orchestrator Tab 一份 registry |
| **被开发项目** 下的 `tasks/W1.md` … `tasks/W4.md` | Worker 任务单（写在 `project` 目录里，不是 $ORCH） |

读取配置：

```bash
$ORCH/bin/orchestrator-config.sh show
```

修改后提醒人类：`rex config reload`（在 Rex server 本机）。

---

## 3. 打开 Orchestrator Tab

在 **目标项目的 Rex session** 里执行其一：

- 快捷键：`Ctrl+b` 再 `c`（需已 `install.sh` + `rex config reload`）
- CLI：  
  `rex do orchestrator_tab project=/absolute/path/to/project`
- 一次性覆盖模型：  
  `rex do orchestrator_tab project=... lead_model=sonnet worker_model=anthropic/claude-sonnet-4-6`

**注意**：点击 Rex 标签栏 **「+」** 一般是空 tab（`client.tab.new`），**不会**自动 1+4 布局。

**project 解析顺序**：显式 `project=...` → 触发 action 的当前窗格进程 cwd（`Ctrl+b c` 时就是当前 pane 所在目录）→ 配置里的 `default_project`（`local.lua` / `user.json`）。

---

## 4. Registry（Lead / 派活前必读）

```bash
$ORCH/bin/orchestrator-registry.sh              # 最新一个 tab
$ORCH/bin/orchestrator-registry.sh --list       # 所有 tab
$ORCH/bin/orchestrator-registry.sh window:UUID  # 指定 window
```

常用 JSON 字段：

- `project` — 项目根目录  
- `lead` — Lead 窗格 block id  
- `workers.W1` … `W4` — Worker block id  
- `worker_cwd` — 各 worker 的 git worktree（若配置）  
- `worker_commands` / `worker_reset_commands` — 各 worker 启动命令与清空上下文命令（`/new` 或 `/clear`）

环境变量：`REGISTRY=/path/to/foo.json` 可 override 给 `orchestrator-accept.sh` / `dispatch.sh`。

---

## 5. Lead Agent 标准流程

### 5.1 规划

1. 理解用户需求，拆成可并行、文件不剧烈冲突的子任务（最多 4 路）。  
2. 若多 worker 同时改同一 git 树，建议人类先跑：  
   `$ORCH/bin/orchestrator-worktrees.sh /path/to/repo`  
   并在 `user.json` / `local.lua` 配置 `worker_cwd`。

### 5.2 写任务单

在 **`project`** 目录（registry 里的 `project`）创建任务：

```bash
cd "$(jq -r .project <<<"$($ORCH/bin/orchestrator-registry.sh)")"
$ORCH/bin/orchestrator-new-task.sh W2 "简短任务标题"
# 编辑 tasks/W2.md：Goal、Tasks、Files、Acceptance、Do not、Done when
```

`--force` 可覆盖已有 `tasks/Wn.md`。

### 5.3 派活

```bash
$ORCH/bin/orchestrator-dispatch.sh W2
# 或自定义首条消息：
$ORCH/bin/orchestrator-dispatch.sh W2 "Read tasks/W2.md. Implement only that scope. Do not git commit. Reply DONE when finished."
# 追问/按 review 意见修改时保留上一轮上下文：
$ORCH/bin/orchestrator-dispatch.sh --keep-context W2 "修复第 42 行的边界问题，完成后回复 DONE"
```

默认会在派活前先给 `workers.W2` 发送清空上下文命令（`pi`/`oi` 发 `/new`，`claude` 发 `/clear`），再 `rex send` 任务消息 + Enter；加 `--keep-context` 可跳过清空。

### 5.4 监控

```bash
BLOCK=$(jq -r '.workers.W2' <<<"$($ORCH/bin/orchestrator-registry.sh)")
rex capture -b "$BLOCK" --trim --unwrap | tail -100
```

可选后台（人类另开终端）：

```bash
$ORCH/bin/orchestrator-watch.sh
```

Worker 输出 **DONE** 后会在 Lead 窗格打一行提示（轮询，非实时）。

### 5.5 Review

```bash
CWD=$(jq -r '.worker_cwd.W2 // .project' <<<"$REG")
git -C "$CWD" status
git -C "$CWD" diff
```

对照 `tasks/W2.md` 的 Acceptance criteria。

### 5.6 验收通过 → commit + 清空 worker 上下文

```bash
$ORCH/bin/orchestrator-accept.sh W2 "feat(scope): 人类可读的 commit message"
# 只提交、不清空上下文：
$ORCH/bin/orchestrator-accept.sh W2 "feat: ..." --no-reset
# 仅清空 worker 上下文（发送 /new 或 /clear）：
rex do orchestrator_reset_worker worker=W2
```

**Lead 规则**

- 默认 **不要在 Lead 窗格亲自实现** Worker 任务（除非用户明确要求）。  
- 同一 Worker **同一时间一个任务**。  
- 不要帮 Worker 擅自 `git commit`（用 `orchestrator-accept.sh` 统一提交）。

---

## 6. Worker Agent（W1–W4）标准流程

1. **识别自己**：用户或 Lead 消息里会写 `tasks/Wn.md` 或 "You are W2"。  
2. **只读任务文件**：`{project}/tasks/Wn.md`，严格按 Scope / Do not。  
3. **工作目录**：优先该 worker 的 worktree（`worker_cwd.Wn`），否则 `project`。  
4. **实现 + 自测**（任务里要求的测试/构建）。  
5. **结束格式**（Lead / watch 脚本会认）：

   ```text
   DONE
   - path/to/file1
   - path/to/file2
   ```

6. **禁止**（除非任务写明）：`git commit`、改无关文件、动其他 worker 分支。

---

## 7. 命令速查

| 脚本 | 用途 |
|------|------|
| `install.sh [--symlink\|--copy\|--uninstall]` | 安装/卸载 Rex 模块 |
| `orchestrator-config.sh` | 交互配置 agent/model → `user.json` |
| `orchestrator_tab`（Rex action） | 新建 1+4 tab |
| `orchestrator-registry.sh` | 读 registry |
| `orchestrator-new-task.sh Wn "title"` | 生成 `tasks/Wn.md` |
| `orchestrator-dispatch.sh Wn [msg]` | 派活到窗格 |
| `orchestrator-watch.sh` | DONE 轮询通知 Lead |
| `orchestrator-worktrees.sh REPO` | 创建四 worktree |
| `orchestrator-accept.sh Wn "msg" [--no-reset]` | review 通过后 commit + 可选 reset |
| `orchestrator-selftest.sh` | 本地自检 |

Rex 常用：

```bash
rex config check
rex config reload
rex capture -b 'block:...' --trim --unwrap
rex send -b 'block:...' 'text'
rex send-key -b 'block:...' enter
```

---

## 8. 安装（Agent 帮人类一次性做完）

```bash
git clone https://github.com/songjingwei/rex-orchestrator.git
cd rex-orchestrator
./bin/install.sh --symlink    # Windows: .\bin\install.ps1 or Git Bash
./bin/orchestrator-config.sh
rex config reload
./bin/orchestrator-selftest.sh
```

Windows / Linux path details: **`docs/PLATFORMS.md`**.

可选安装 Skill（oi / Cursor 等）：

```bash
ln -sf "$PWD/skills/rex-orchestrator-lead" ~/.agents/skills/rex-orchestrator-lead
ln -sf "$PWD/skills/rex-orchestrator-worker" ~/.agents/skills/rex-orchestrator-worker
```

在 **业务项目** 的 `CLAUDE.md` 中加一句：Lead 遵循 `rex-orchestrator/docs/AGENT-GUIDE.md`。

---

## 9. 故障排查

| 现象 | Agent 应检查 |
|------|----------------|
| `no action orchestrator_tab` | `rex config reload`；`grep orchestrator ~/.config/rex/init.lua` |
| `dispatch` / `accept` exit 2 | 是否先开过 orchestrator tab；`orchestrator-registry.sh` 是否有 workers |
| 点 + 是空 shell | 正常；改用 `Ctrl+b c` 或 `rex do orchestrator_tab` |
| Worker 没 yolo | `user.json` 的 `extra_args` 是否含 `--approve`（pi）/ `--yolo`（oi）；Lead 是否含 `--dangerously-skip-permissions` |
| 四 worker 互相覆盖文件 | 未用 worktree；派活前拆任务或建 worktree |

---

## 10. 延伸阅读

- 人类安装：`docs/INSTALL.md`  
- 配置详解：`docs/configuration.md`  
- Registry 字段：`docs/registry-schema.md`  
- 布局与 block 顺序：`docs/layout-block-order.md`  

**文档版本**：与仓库 `main` 同步；改 CLI/registry 时请同时更新本文。
