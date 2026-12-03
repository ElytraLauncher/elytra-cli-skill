#!/usr/bin/env bash
# Launch elytra-cli on a headless Linux host: Xvfb + software OpenGL + null audio.
# Every argument is passed through to `elytra-cli launch`.
#   ELYTRA_CLI_BIN  path to the elytra-cli binary (default: elytra-cli on PATH)
#   --dry-run       print the JVM command without launching (skips Xvfb)
set -euo pipefail

BIN="${ELYTRA_CLI_BIN:-elytra-cli}"

if ! command -v "$BIN" >/dev/null 2>&1; then
  echo "error: elytra-cli not found ('$BIN'); install it or set ELYTRA_CLI_BIN" >&2
  exit 1
fi

# --dry-run only prints the command and needs no display.
for arg in "$@"; do
  if [ "$arg" = "--dry-run" ]; then
    exec "$BIN" launch "$@"
  fi
done

if ! command -v xvfb-run >/dev/null 2>&1; then
  echo "error: xvfb-run not found; install Xvfb (xvfb / xorg-x11-server-Xvfb)" >&2
  exit 1
fi

exec xvfb-run -a -s "-screen 0 1280x800x24" \
  env LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEO_FORCE_EGL=1 ALSOFT_DRIVERS=null \
  "$BIN" launch "$@"