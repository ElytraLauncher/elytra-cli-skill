---
name: elytra-cli
description: Install, launch, repair, back up and manage Minecraft from the terminal with the elytra-cli launcher (cross-platform Windows/Linux/macOS, powered by elytra-core). Use when the user wants to play or install a Minecraft version via elytra-cli, manage offline / external (Yggdrasil) / Microsoft accounts, detect or pin a Java runtime, browse remote versions, diagnose Java / network / game-dir problems with doctor, or run the game headless or in CI. Triggers include "elytra-cli", "install/launch Minecraft", "offline account", "java use", "repair/backup instance", "headless launch".
---

# Elytra CLI

## Overview

Drive the `elytra-cli` Minecraft launcher (built on elytra-core) to install
versions, manage accounts and Java, launch the game, and self-heal instances —
identically on Windows, Linux and macOS. Prefer the real binary over guessing;
inspect state with `list` / `doctor` before acting.

## Preflight

1. Confirm the binary is available: `elytra-cli --version`. If it is missing,
   install it (see the repo README: prebuilt release archive, `cargo install
   --git …`, or `nix run github:ElytraLauncher/elytra-cli`) and put it on `PATH`.
2. Run `elytra-cli doctor` to check Java, the game directory and network. Resolve
   anything it flags before launching.
3. For machine-readable output, set `NO_COLOR=1` (or pass `--no-color`).

## Core workflows

Run these in order for a first launch; skip steps already satisfied.

```sh
elytra-cli doctor                      # environment check
elytra-cli install 1.21.4              # omit version for the latest release
elytra-cli account add-offline Steve   # offline account (or external / microsoft)
elytra-cli launch --follow             # play, streaming the game log
```

- **Install** — `install [version] [--name <instance>]`. No version = latest
  release. `--name` sets the instance directory (defaults to the version id).
  Use `versions [--all] [--search <substr>]` to browse remote versions first.
- **Accounts** — `account add-offline <name>` (offline/cracked, single-player &
  LAN only), `account add-external --server <url> --user <email>` (Yggdrasil,
  e.g. LittleSkin), `account login-microsoft` (opens a browser, PKCE).
  `account list` marks the default with ★; `account use <name>` sets it;
  `account remove <name>` deletes it. `launch --account <name>` overrides for one
  run. External accounts refresh automatically before launch.
- **Java** — `java list` scans installed runtimes; `java use <path>` pins a java
  executable or `JAVA_HOME`. `launch --java <path>` overrides for one run.
  elytra-core auto-selects a compatible JDK per version; see
  `references/troubleshooting.md` for the compatibility rules.
- **Launch** — `launch [name] [--follow] [--memory <MiB>] [--width <N>]
  [--height <N>] [--account <name>] [--java <path>] [--dry-run]`. No name = the
  only/last installed instance. `--follow` streams output and forwards
  Ctrl-C/SIGTERM to a clean shutdown. `--dry-run` prints the exact JVM command
  without running it — use it to verify arguments before a real launch.
- **Maintain** — `list` shows instances; `repair [name]` re-downloads
  missing/corrupt files; `backup [name]` snapshots worlds (keeps 5).

## Headless / CI

On a headless Linux host (no display, no sound card) use the bundled wrapper,
which supplies Xvfb + software GL + null audio:

```sh
scripts/launch-headless.sh --follow --memory 2048
# equivalently, by hand:
xvfb-run -a -s "-screen 0 1280x800x24" \
  env LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEO_FORCE_EGL=1 ALSOFT_DRIVERS=null \
  elytra-cli launch --follow
```

The wrapper passes all arguments through to `elytra-cli launch`, honours
`ELYTRA_CLI_BIN` to point at a specific binary, and skips Xvfb for `--dry-run`.
Ctrl-C/SIGTERM still cancels cleanly. Read `references/troubleshooting.md` before
debugging a headless launch.

## Diagnose problems

Start with `elytra-cli doctor`, then `launch --dry-run` to inspect the command.
Map symptoms to fixes in `references/troubleshooting.md` (Java too old / legacy
launchwrapper, missing files → `repair`, network/source, no instance/account,
headless GL/audio). Do not invent flags — the full surface is in
`references/commands.md`.

## Conventions & safety

- Offline accounts cannot join online/authenticated servers; say so when relevant.
- Never print or commit tokens, account credentials or auth-server secrets;
  redact logs before sharing them.
- Use `ELYTRA_GAME_DIR` / `ELYTRA_CONFIG_DIR` to sandbox a throwaway game/config
  directory instead of touching the user's real one.
- `--source <auto|mirror|official>` controls download origin (default `auto`);
  switch to `official` if a mirror is stale or unreachable.

## Resources

- `references/commands.md` — every command, flag, alias and environment variable.
- `references/troubleshooting.md` — doctor output, Java compatibility rules,
  headless launch, and common failure → fix mappings.
- `scripts/launch-headless.sh` — Xvfb + software-GL + null-audio launch wrapper.