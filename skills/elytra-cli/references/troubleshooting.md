# Troubleshooting elytra-cli

Diagnose with `elytra-cli doctor` first, then `launch --dry-run` to inspect the
exact JVM command. Match the symptom below.

## Java compatibility (why a launch is blocked)

elytra-core checks the selected Java major version against the version's
declared `javaVersion.majorVersion` before launching. Rules, in order:

1. **Too old (blocked).** If the selected Java major is below the version's
   required major, launch is blocked: "this version needs Java N or higher".
   Bytecode is not downward-compatible. Fix: `java use <newer JDK>` or
   `launch --java <path>`. Auto-selection normally matches the requirement.
2. **Legacy launchwrapper (blocked).** Versions whose main class is
   `net.minecraft.launchwrapper.Launch` (vanilla ≤ 1.12.2 and old Forge) require
   **Java 8 exactly**; Java 9+ is blocked because launchwrapper casts the class
   loader to `URLClassLoader`, which fails on modern Java. Fix: pin Java 8.
3. **Java-8-era loaders (warning only).** 1.13–1.16.5 Forge/NeoForge/OptiFine
   officially support only Java 8; newer Java warns but still launches. Vanilla
   and Fabric/Quilt of that era are unaffected. Fix if it fails: pin Java 8.
4. **Modern versions** run fine on newer Java (e.g. a Java-21 version on Java 25).

Do not hardcode a version→JDK table; read the requirement from the version and
let `java list` / `doctor` / auto-selection report compatibility. A
`UnsupportedClassVersionError` at runtime means the selected Java is too old —
pin a newer one.

## Missing or corrupt files

Symptom: launch fails on a missing jar/library/asset, or checksum mismatch.
Fix: `elytra-cli repair [name]` re-downloads missing/corrupt files. `repair`
reports "nothing to repair" when the instance is intact.

## No instance / no account

- "No instances installed" → `elytra-cli install [version]` first; `list` shows
  what exists.
- "No accounts saved" → `account add-offline <name>` (or external/microsoft),
  then `account use <name>`.
- `launch <name>` with an unknown instance fails; check `list` for the exact name.

## Network / downloads

- Slow or failing downloads → switch source: `--source official` (bypass a stale
  mirror) or `--source mirror` (accelerate in regions where official is slow).
  Default is `auto`.
- `doctor` reports network reachability; if it fails, check connectivity/proxy
  before retrying. `ELYTRA_LOG=debug` surfaces core download logs on stderr.

## Headless / CI launch (Linux)

A real launch needs an X display, OpenGL and (optionally) audio. On a headless
box use `scripts/launch-headless.sh`, or run by hand:

```sh
xvfb-run -a -s "-screen 0 1280x800x24" \
  env LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEO_FORCE_EGL=1 ALSOFT_DRIVERS=null \
  elytra-cli launch --follow
```

- `LIBGL_ALWAYS_SOFTWARE=1` — software OpenGL when there is no GPU/driver.
- `SDL_VIDEO_FORCE_EGL=1` — force the EGL path under Xvfb.
- `ALSOFT_DRIVERS=null` — OpenAL null driver; without a sound card the sound
  engine otherwise fails to open a device. The e2e "ready" marker is
  `Sound engine started`, which is unreachable if audio init aborts.
- Missing `xvfb-run` → install Xvfb (`xvfb` / `xorg-x11-server-Xvfb`).
- `--dry-run` needs no display; the wrapper skips Xvfb for it.

## Clean shutdown / orphan processes

`--follow` forwards Ctrl-C and SIGTERM to elytra-core's cancel path, which
terminates the game cleanly (no orphans). When scripting, send SIGTERM to the
process group and wait; a healthy cancel logs "terminated by signal" or "exited
cleanly", not "launch was cancelled while starting".

## Sandboxing

To avoid touching the user's real game/config, point both at a throwaway dir:

```sh
ELYTRA_GAME_DIR=/tmp/mc ELYTRA_CONFIG_DIR=/tmp/mc-cfg NO_COLOR=1 \
  elytra-cli install 1.21.4
```

## Output parsing

Set `NO_COLOR=1` (or `--no-color`) so ANSI escapes do not pollute parsed output.
Game output is streamed with `--follow`; the launcher also writes
`logs/elytra-launch.log` under the game directory.