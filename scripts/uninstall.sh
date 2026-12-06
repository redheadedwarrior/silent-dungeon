#!/usr/bin/env bash
# Removes the plugin. --all also removes BepInEx (including other plugins and configs).
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh"

rm -rf "$GAME_DIR/BepInEx/plugins/SilentDungeon"
echo "Removed the Silent Dungeon plugin."

if [[ "${1:-}" == "--all" ]]; then
    LIST="$GAME_DIR/.silent-dungeon-bepinex-files"
    if [[ ! -f "$LIST" ]]; then
        echo "No install record found; not touching BepInEx." >&2
        exit 1
    fi
    grep -v '/$' "$LIST" | while IFS= read -r f; do rm -f "$GAME_DIR/$f"; done
    rm -rf "$GAME_DIR/BepInEx" "$GAME_DIR/dotnet"
    rm -f "$LIST"
    echo "Removed BepInEx. Clear the Steam launch option too."
fi
