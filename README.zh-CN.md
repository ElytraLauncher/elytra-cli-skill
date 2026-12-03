# Elytra CLI 技能

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![elytra-cli](https://img.shields.io/badge/powered%20by-elytra--cli-orange.svg)](https://github.com/ElytraLauncher/elytra-cli)

[English](README.md) | **简体中文**

一个 [Agent Skill](https://agentskills.io)（智能体技能），让 AI 编程智能体学会驱动
**[elytra-cli](https://github.com/ElytraLauncher/elytra-cli)** 我的世界启动器：
安装版本、管理账号与 Java、启动游戏、修复 / 备份实例——在
**Windows、Linux、macOS** 上命令完全一致。它遵循开放的 `SKILL.md` 标准，
因此可用于 Claude Code、Cursor、Codex、OpenCode 等
[75+ 种智能体](https://github.com/vercel-labs/skills)。技能封装的是真实二进制，而非取代它。

## 用处

安装后，只要你让智能体做启动器相关的事，技能就会自动触发，例如：

- *“安装 Minecraft 1.21.4 并启动。”*
- *“添加离线账号 Steve 并用它游玩。”*
- *“用微软 / LittleSkin 登录并设为默认。”*
- *“我有哪些 Java 运行时？固定用 Java 21。”*
- *“游戏启动不了，帮我排查。”*（运行 `doctor`，依据 Java 兼容规则给出
  `repair` / 换更新 JDK / 切换下载源等建议）
- *“在 CI 里无头启动游戏。”*（使用随附的 Xvfb 包装脚本）

技能把那些「不显然」的知识固化下来，让智能体一次做对：

- 完整的 `elytra-cli` 命令 / 标志 / 别名 / 环境变量面；
- elytra-core 的 **Java 兼容规则**（版本声明的主版本是硬下界；≤ 1.12.2 的
  老式 `launchwrapper` 必须 Java 8；1.13–1.16.5 的 Forge/OptiFine 仅提示）；
- 经过测试的**无头启动**配方（Xvfb + 软件 OpenGL + 空音频），以及
  Ctrl-C/SIGTERM 的干净退出；
- 安全约定：离线账号仅限单人 / 局域网、绝不泄露令牌、用
  `ELYTRA_GAME_DIR` / `ELYTRA_CONFIG_DIR` 做沙箱隔离。

### 加载方式（渐进式披露）

| 层级 | 文件 | 何时加载 |
| --- | --- | --- |
| 元数据 | `SKILL.md` frontmatter（`name` + `description`） | 始终在上下文中 |
| 指令 | `SKILL.md` 正文 | 技能触发时 |
| 参考 | `references/commands.md`、`references/troubleshooting.md` | 按需 |
| 脚本 | `scripts/launch-headless.sh` | 无头启动时执行 |

## 安装方式

> **前置条件：** 技能驱动的是 `elytra-cli` 二进制，请先安装它并加入 `PATH`——
> 下载[发布压缩包](https://github.com/ElytraLauncher/elytra-cli/releases/latest)、
> `cargo install --git https://github.com/ElytraLauncher/elytra-cli.git`，或
> `nix run github:ElytraLauncher/elytra-cli`。游玩还需要 Java 运行时。

### 方式 A — 一条命令（推荐）

需要 Node.js 22.20 或更高版本，使用开放的 [skills CLI](https://github.com/vercel-labs/skills)：

```sh
npx skills add ElytraLauncher/elytra-cli-skill
```

它会检测本机已安装的编程智能体，并让你选择安装到哪个。常用变体：

```sh
npx skills add ElytraLauncher/elytra-cli-skill -g                          # 所有项目可用
npx skills add ElytraLauncher/elytra-cli-skill --skill elytra-cli -a claude-code -y   # 非交互
npx skills list      # 已安装的技能
npx skills update    # 更新技能
npx skills remove    # 移除技能
```

### 方式 B — 手动（任意智能体）

克隆仓库，然后把 **`skills/elytra-cli/`** 文件夹复制或软链到你的智能体的技能目录。
文件夹名须保持 `elytra-cli`，以与技能的 `name` 一致。

```sh
git clone https://github.com/ElytraLauncher/elytra-cli-skill.git
cd elytra-cli-skill
```

下面以 Claude Code 的目录为例；其他智能体请用它自己的技能目录（方式 A 会自动填好）。

| 范围 | 路径 | 生效范围 |
| --- | --- | --- |
| 个人 | `~/.claude/skills/elytra-cli` | 你的所有项目 |
| 项目 | `.claude/skills/elytra-cli` | 当前仓库（提交即可共享） |

```sh
# 个人 — 复制
mkdir -p ~/.claude/skills
cp -r skills/elytra-cli ~/.claude/skills/elytra-cli

# 个人 — 改用软链接，这样 git pull 即可保持更新
ln -s "$(pwd)/skills/elytra-cli" ~/.claude/skills/elytra-cli

# 项目
mkdir -p .claude/skills
cp -r skills/elytra-cli .claude/skills/elytra-cli
```

### 启用与验证

多数智能体会自动发现技能。直接调用 `/elytra-cli`，或用自然语言提问
（*“安装 Minecraft 1.21.4 并启动”*）——`description` 会自动触发该技能。
要确认已加载，可列出技能（如 Claude Code 的 `/skills`，或 `npx skills list`）。
若新加的技能没出现，重新加载技能（如 `/reload-skills`）或重启会话。

## 仓库结构

```
elytra-cli-skill/
├── README.md            # 英文
├── README.zh-CN.md      # 本文件（简体中文）
├── LICENSE              # GPL-3.0-only
└── skills/
    └── elytra-cli/      # 技能本体（文件夹名 == 技能名）
        ├── SKILL.md
        ├── references/
        │   ├── commands.md
        │   └── troubleshooting.md
        └── scripts/
            └── launch-headless.sh
```

## 环境要求

- 支持 [Agent Skills](https://agentskills.io)（`SKILL.md`）标准的 AI 编程智能体。
- `PATH` 上有 `elytra-cli`（技能调用真实二进制）。
- 游玩所需的 Java 运行时（依 Minecraft 版本而定：JDK 8/17/21/25）。
- Linux 无头启动需要 `xvfb-run`（Xvfb）——包装脚本会自动提供软件 GL 与空音频。
- 使用 `npx skills` 需要 Node.js 22.20+。

## 许可证

GPL-3.0-only，与 [elytra-cli](https://github.com/ElytraLauncher/elytra-cli)
和 [elytra-core](https://github.com/ElytraLauncher/elytra-core) 一致。
与 Mojang 或 Microsoft 无隶属关系。