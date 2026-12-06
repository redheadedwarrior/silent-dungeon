#!/usr/bin/env bash
# Installs BepInEx 6 (IL2CPP, win-x64) into the game folder.
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh"

BEPINEX_URL="https://builds.bepinex.dev/projects/bepinex_be/793/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.793%2Bdbc82f0.zip"
BEPINEX_SHA256="5b63d7d0e92a2448ccd13b738ff95ff1cc1026c6d718555d4df8e6c824953ac4"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/silent-dungeon"

if [[ -f "$GAME_DIR/winhttp.dll" || -d "$GAME_DIR/BepInEx/core" ]]; then
    echo "BepInEx is already installed in $GAME_DIR."
    exit 0
fi

mkdir -p "$CACHE"
ZIP="$CACHE/bepinex-be793.zip"
if [[ ! -f "$ZIP" ]]; then
    echo "Downloading BepInEx 6.0.0-be.793..."
    curl -fsSL -o "$ZIP" "$BEPINEX_URL"
fi
if [[ "$(sha256_of "$ZIP")" != "$BEPINEX_SHA256" ]]; then
    echo "Checksum mismatch for $ZIP; delete it and rerun." >&2
    exit 1
fi

# File list used by uninstall.sh --all
unzip -Z1 "$ZIP" > "$GAME_DIR/.silent-dungeon-bepinex-files"
unzip -q -n "$ZIP" -d "$GAME_DIR"
mkdir -p "$GAME_DIR/BepInEx/plugins"

cat <<EOF

BepInEx installed into: $GAME_DIR

Next steps:
  1. Make Wine load BepInEx's winhttp.dll:
       Linux (Steam/Proton): launch option  WINEDLLOVERRIDES="winhttp=n,b" %command%
       macOS (CrossOver/Whisky): in the bottle's Wine configuration, Libraries tab,
       add "winhttp" and set it to "Native then Builtin"
  2. Launch the game once, wait for the main menu, then quit.
     This generates BepInEx/interop/ (takes a few minutes).
  3. ./scripts/build.sh
EOF
