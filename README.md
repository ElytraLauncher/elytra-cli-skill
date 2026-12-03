# Elytra CLI Skill

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![elytra-cli](https://img.shields.io/badge/powered%20by-elytra--cli-orange.svg)](https://github.com/ElytraLauncher/elytra-cli)

**English** | [简体中文](README.zh-CN.md)

An [Agent Skill](https://agentskills.io) that teaches AI coding agents to drive the
**[elytra-cli](https://github.com/ElytraLauncher/elytra-cli)** Minecraft launcher:
install versions, manage accounts and Java, launch the game, and repair / back up
instances — identically on **Windows, Linux and macOS**. It follows the open
`SKILL.md` standard, so it works with Claude Code, Cursor, Codex, OpenCode and
[75+ other agents](https://github.com/vercel-labs/skills). The skill wraps the real
binary; it does not replace it.

## What it does

Once installed, the skill triggers whenever you ask the agent to do Minecraft
launcher work, for example:

- *"Install Minecraft 1.21.4 and launch it."*
- *"Add an offline account Steve and play with it."*
- *"Log in with Microsoft / LittleSkin and set it as default."*
- *"Which Java runtimes do I have? Pin Java 21."*
- *"My game won't launch — diagnose it."* (runs `doctor`, reads the Java-compat
  rules, suggests `repair` / a newer JDK / a source switch)
- *"Launch the game headless in CI."* (uses the bundled Xvfb wrapper)

It encodes the non-obvious parts so the agent gets them right the first time:

- the full `elytra-cli` command / flag / alias / environment surface;
- elytra-core's **Java compatibility rules** (required major version is a hard
  floor; legacy `launchwrapper` ≤ 1.12.2 needs Java 8; 1.13–1.16.5
  Forge/OptiFine only warn);
- a tested **headless launch** recipe (Xvfb + software OpenGL + null audio) and
  clean Ctrl-C/SIGTERM shutdown;
- safety conventions: offline accounts are single-player/LAN only, never leak
  tokens, sandbox with `ELYTRA_GAME_DIR` / `ELYTRA_CONFIG_DIR`.

### How it loads (progressive disclosure)

| Level | File | When loaded |
| --- | --- | --- |
| Metadata | `SKILL.md` frontmatter (`name` + `description`) | always in context |
| Instructions | `SKILL.md` body | when the skill triggers |
| Reference | `references/commands.md`, `references/troubleshooting.md` | as needed |
| Script | `scripts/launch-headless.sh` | executed for headless launches |

## Installation

> **Prerequisite:** the skill drives the `elytra-cli` binary, so install that
> first and put it on your `PATH` — grab a
> [release archive](https://github.com/ElytraLauncher/elytra-cli/releases/latest),
> `cargo install --git https://github.com/ElytraLauncher/elytra-cli.git`, or
> `nix run github:ElytraLauncher/elytra-cli`. A Java runtime is required to play.

### Option A — one command (recommended)

With Node.js 22.20 or later, use the open [skills CLI](https://github.com/vercel-labs/skills):

```sh
npx skills add ElytraLauncher/elytra-cli-skill
```

It detects your installed coding agents and lets you choose where to install.
Handy variants:

```sh
npx skills add ElytraLauncher/elytra-cli-skill -g                          # across all projects
npx skills add ElytraLauncher/elytra-cli-skill --skill elytra-cli -a claude-code -y   # non-interactive
npx skills list      # what is installed
npx skills update    # update installed skills
npx skills remove    # remove installed skills
```

### Option B — manual (any agent)

Clone the repo, then copy or symlink the **`skills/elytra-cli/`** folder into your
agent's skills directory. Keep the folder named `elytra-cli` so it matches the
skill's `name`.

```sh
git clone https://github.com/ElytraLauncher/elytra-cli-skill.git
cd elytra-cli-skill
```

Claude Code locations are shown below; for another agent use its own skills
directory (Option A fills it in automatically).

| Scope | Path | Loads in |
| --- | --- | --- |
| Personal | `~/.claude/skills/elytra-cli` | all your projects |
| Project | `.claude/skills/elytra-cli` | this repository (commit it to share) |

```sh
# personal — copy
mkdir -p ~/.claude/skills
cp -r skills/elytra-cli ~/.claude/skills/elytra-cli

# personal — symlink instead, so `git pull` keeps it current
ln -s "$(pwd)/skills/elytra-cli" ~/.claude/skills/elytra-cli

# project
mkdir -p .claude/skills
cp -r skills/elytra-cli .claude/skills/elytra-cli
```

### Activate and verify

Most agents discover skills automatically. Invoke `/elytra-cli`, or just ask in
natural language (*"install Minecraft 1.21.4 and launch it"*) — the `description`
triggers the skill. To confirm it loaded, list skills (e.g. `/skills` in Claude
Code, or `npx skills list`). If a newly added skill does not appear, reload skills
(e.g. `/reload-skills`) or restart the session.

## Repository layout

```
elytra-cli-skill/
├── README.md            # this file (English)
├── README.zh-CN.md      # 简体中文
├── LICENSE              # GPL-3.0-only
└── skills/
    └── elytra-cli/      # the skill (folder name == skill name)
        ├── SKILL.md
        ├── references/
        │   ├── commands.md
        │   └── troubleshooting.md
        └── scripts/
            └── launch-headless.sh
```

## Requirements

- An AI coding agent that supports the [Agent Skills](https://agentskills.io)
  (`SKILL.md`) standard.
- `elytra-cli` on `PATH` (the skill calls the real binary).
- A Java runtime to play (JDK 8/17/21/25 depending on the Minecraft version).
- For headless Linux launches: `xvfb-run` (Xvfb) — the wrapper supplies software
  GL and null audio automatically.
- For `npx skills`: Node.js 22.20+.

## License

GPL-3.0-only, same as [elytra-cli](https://github.com/ElytraLauncher/elytra-cli)
and [elytra-core](https://github.com/ElytraLauncher/elytra-core).
Not affiliated with Mojang or Microsoft.