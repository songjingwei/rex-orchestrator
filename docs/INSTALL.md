# 用户安装指南

Rex 没有「插件商店」。安装方式：**克隆本仓库 → 运行安装脚本 → 重载 Rex 配置**。

**系统差异：** [PLATFORMS.md](PLATFORMS.md)（Windows 请用 `bin\install.ps1` 或 Git Bash）

## 前置条件

| 依赖 | 用途 |
|------|------|
| [Rex](https://www.superlogical.com/rex/) | 终端多窗格；本机需能运行 `rex` 且 server 已启动 |
| `claude` | 左侧 Lead 窗格（Claude Code） |
| `pi` | 右侧 4 个 Worker 窗格（可改 `local.lua` / `user.json`；也兼容 `oi`） |
| `jq` | `orchestrator-registry.sh` / accept 脚本 |
| `git` | 可选：worktree 脚本 |

## 标准安装（推荐）

```bash
# 1. 克隆
git clone https://github.com/songjingwei/rex-orchestrator.git
cd rex-orchestrator

# 2. 安装到 Rex 配置目录（默认符号链接，更新仓库即生效）
./bin/install.sh

# 3. 让 Rex 加载新配置（必须在 server 本机执行）
rex config reload
```

安装脚本会：

- 将 `rex/orchestrator/` 链到或复制到 `~/.config/rex/orchestrator/`
- 在 `~/.config/rex/init.lua` **末尾追加**一段带标记的配置（重复运行不会重复追加）
- 若没有则生成 `~/.config/rex/orchestrator/local.lua`（本地路径、命令）
- 创建 `~/.local/share/rex-orchestrator/registries/`

## 安装方式对比

| 命令 | 行为 | 适合谁 |
|------|------|--------|
| `./bin/install.sh` 或 `--symlink` | `~/.config/rex/orchestrator` → 仓库内 Lua | 会 `git pull` 更新的人 |
| `./bin/install.sh --copy` | 复制 Lua 到配置目录，与仓库脱钩 | 只装一次、自己改配置的人 |

**符号链接时请不要删除克隆目录**，否则 Rex 会找不到模块。

## 安装后配置（必做一项）

运行向导（推荐，不用写 Lua）：

```bash
./bin/orchestrator-config.sh
rex config reload
```

或编辑 `~/.config/rex-orchestrator/user.json`（安装时自动创建）。

高级用户仍可用 `~/.config/rex/orchestrator/local.lua`。

## 可选步骤

### 把脚本加入 PATH

```bash
export PATH="$PATH:$HOME/src/rex-orchestrator/bin"   # 写入 ~/.zshrc
```

或始终用绝对路径调用 `.../rex-orchestrator/bin/orchestrator-registry.sh`。

### Lead 的 Claude / Skill

- **Agent 教程（Lead / Worker 都看）：** [docs/AGENT-GUIDE.md](AGENT-GUIDE.md)
- 把 `templates/CLAUDE-lead.md` 内容合并进项目的 `CLAUDE.md`，或链 Skill：
  ```bash
  ln -sf "$PWD/skills/rex-orchestrator-lead" ~/.agents/skills/rex-orchestrator-lead
  ln -sf "$PWD/skills/rex-orchestrator-worker" ~/.agents/skills/rex-orchestrator-worker
  ```

### Rex for Mac：用 Cmd+T 打开编排布局

默认 **Cmd+T** 是空标签（`client.tab.new`）。若要「新开标签 = 1 Lead + 4 Worker」：

1. 打开 Rex 命令面板（`Cmd+Shift+P`），搜索 **Keyboard Shortcuts**。
2. 找到 **New Tab**（`client.tab.new`），删掉或改掉原有 `cmd+t` 绑定。
3. 在同一界面为自定义 action 绑定快捷键：
   - 动作名：`orchestrator_tab`（需已 `rex config reload`）
   - 或在命令面板运行一次 **New Orchestrator Tab (1 lead + workers)**，再绑键。

也可不改 Cmd+T，继续用本仓库绑定的 **`Ctrl+b` 然后 `c`**（见 `rex/init-snippet.lua`）。

### 后台监听 Worker 写出 DONE

在单独终端或 Lead 所在 session 运行（会持续到 `--for` 超时或 Ctrl+C）：

```bash
./bin/orchestrator-watch.sh
# 或指定 session：ORCHESTRATOR_WATCH_SESSION='session:...' ./bin/orchestrator-watch.sh
```

Worker 输出里出现 `DONE` 时，会向 **Lead** 窗格发送一行提示。

## 验证安装

```bash
rex config check          # 应显示 actions: 2，无 error
rex do orchestrator_tab project=$HOME   # 应返回 window_id、registry 路径
```

在 Rex 里按 `Ctrl+b` 再按 `c`，应出现左侧 Claude、右侧 4 个 pi 的标签页。

## 卸载

```bash
cd /path/to/rex-orchestrator
./bin/install.sh --uninstall
rex config reload
```

不会自动删除 `~/.local/share/rex-orchestrator/` 下的 registry 文件。

## 常见问题

**`rex config check` 报错 orchestrator**  
检查 `~/.config/rex/orchestrator/` 是否存在且 `init.lua` 里仍有 `require("orchestrator")` 块。

**`rex config reload` 在 SSH 远端失败**  
配置只能在 **Rex server 所在机器** 上 reload。

**想改 Worker 数量或命令**  
在 `local.lua` 里覆盖 `worker_command`、`lead_command` 等（见 `defaults.lua` 字段名）。
