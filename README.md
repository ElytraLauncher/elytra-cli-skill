# Elytra CLI Skill

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![elytra-cli](https://img.shields.io/badge/powered%20by-elytra--cli-orange.svg)](https://github.com/ElytraLauncher/elytra-cli)

**English** | [简体中文](README.zh-CN.md)

A Qoder CLI skill that teaches the agent to drive the
**[elytra-cli](https://github.com/ElytraLauncher/elytra-cli)**
Minecraft launcher: install versions, manage accounts and Java, launch the game,
and repair / back up instances — identically on **Windows, Linux and macOS**.
The skill wraps the real binary; it does not replace it.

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

Clone this repo, then copy the **`elytra-cli/` skill folder** (not the repo root)
into your Qoder CLI skills directory. The folder name must stay `elytra-cli` so
it matches the skill's `name`.

```sh
git clone https://github.com/ElytraLauncher/elytra-cli-skill.git
cd elytra-cli-skill
```

### Option A — user level (available in every project)

```sh
mkdir -p ~/.qoder/skills
cp -r elytra-cli ~/.qoder/skills/elytra-cli
```

Prefer a symlink so `git pull` keeps it up to date:

```sh
mkdir -p ~/.qoder/skills
ln -s "$(pwd)/elytra-cli" ~/.qoder/skills/elytra-cli
```

### Option B — project level (this repository only)

```sh
mkdir -p /path/to/your/project/.qoder/skills
cp -r elytra-cli /path/to/your/project/.qoder/skills/elytra-cli
```

### Activate and verify

In Qoder CLI:

```
/skills reload      # or restart the session
/skills list        # confirm "elytra-cli" is listed
/elytra-cli         # invoke it explicitly
```

Or just ask in natural language (*"install Minecraft 1.21.4 and launch it"*) —
the `description` triggers the skill automatically.

## Repository layout

```
elytra-cli-skill/
├── README.md            # this file (English)
├── README.zh-CN.md      # 简体中文
├── LICENSE              # GPL-3.0-only
└── elytra-cli/          # the skill (folder name == skill name)
    ├── SKILL.md
    ├── references/
    │   ├── commands.md
    │   └── troubleshooting.md
    └── scripts/
        └── launch-headless.sh
```

## Requirements

- Qoder CLI with skills support.
- `elytra-cli` on `PATH` (the skill calls the real binary).
- A Java runtime to play (JDK 8/17/21/25 depending on the Minecraft version).
- For headless Linux launches: `xvfb-run` (Xvfb) — the wrapper supplies software
  GL and null audio automatically.

## License

GPL-3.0-only, same as [elytra-cli](https://github.com/ElytraLauncher/elytra-cli)
and [elytra-core](https://github.com/ElytraLauncher/elytra-core).
Not affiliated with Mojang or Microsoft.