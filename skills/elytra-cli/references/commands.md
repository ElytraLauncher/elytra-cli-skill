# elytra-cli command reference

Authoritative surface of the `elytra-cli` binary (v0.1.0). Aliases are listed in
parentheses. `[x]` is optional, `<x>` is required.

## Global options (apply to every command)

| Flag | Env | Meaning |
| --- | --- | --- |
| `--game-dir <dir>` | `ELYTRA_GAME_DIR` | Minecraft directory (default: per-OS data dir) |
| `--source <auto\|mirror\|official>` | — | Download source policy (default `auto`) |
| `--no-color` | `NO_COLOR` | Disable colored output |
| — | `ELYTRA_CONFIG_DIR` | Override the config directory |
| — | `ELYTRA_LOG` | Core log level on stderr: `error`/`warn`/`info`/`debug` |
| `--version` / `--help` | — | Print version / help |

Config file (`config.toml`) location:
`~/.config/elytra-cli/` (Linux), `%APPDATA%\elytra-cli\` (Windows),
`~/Library/Application Support/elytra-cli/` (macOS). It records `last_instance`
and the default account.

## install (alias: i)

```
elytra-cli install [version] [--name <instance>]
```

- `version` — version id, e.g. `1.21.4`. Omit for the latest release.
- `--name <instance>` — instance directory name (defaults to the version id).

Downloads client jar, libraries and assets via elytra-core's multi-threaded
downloader, honouring `--source`.

## launch (aliases: play, run)

```
elytra-cli launch [name] [--account <name>] [--memory <MiB>] [--java <path>]
                  [--width <N>] [--height <N>] [--follow] [--dry-run]
```

- `name` — instance name (defaults to the only/last installed instance).
- `--account <name>` — play with this account instead of the default.
- `--memory <MiB>` — max heap in MiB.
- `--java <path>` — java executable or home directory for this run.
- `--width <N>` / `--height <N>` — game window size.
- `--follow` — stay attached, stream game output until exit; forwards
  Ctrl-C/SIGTERM to elytra-core's cancel path for a clean shutdown.
- `--dry-run` — print the launch command without running it.

## list (alias: ls)

```
elytra-cli list
```

List installed instances.

## versions

```
elytra-cli versions [--all] [--search <substr>]
```

- `--all` — include snapshots and old builds.
- `--search <substr>` — filter by substring.

Prints the remote version manifest and the latest release.

## account

```
elytra-cli account add-offline <name>
elytra-cli account add-external --server <url> --user <email>
elytra-cli account login-microsoft
elytra-cli account list
elytra-cli account use <name>
elytra-cli account remove <name>
```

- `add-offline <name>` — offline / cracked account (single-player & LAN only).
- `add-external --server <url> --user <email>` — third-party Yggdrasil server,
  e.g. `--server https://littleskin.cn/api/yggdrasil`. Prompts for the password;
  tokens are refreshed automatically before launch.
- `login-microsoft` — Microsoft login via browser (PKCE).
- `list` — saved accounts; ★ marks the default.
- `use <name>` — set the default account.
- `remove <name>` — delete a saved account.

## java

```
elytra-cli java list
elytra-cli java use <path>
```

- `list` — scan and list installed Java runtimes.
- `use <path>` — pin a java executable or `JAVA_HOME`.

## repair

```
elytra-cli repair [name]
```

Verify and re-download missing/corrupt instance files. `name` defaults to the
only/last installed instance. Reports "nothing to repair" when intact.

## backup

```
elytra-cli backup [name]
```

Back up the instance's `saves/` worlds (keeps the 5 most recent). `name` defaults
to the only/last installed instance.

## doctor

```
elytra-cli doctor
```

Diagnose the environment: Java runtimes, directory writability and network
reachability. Run this first when something fails.