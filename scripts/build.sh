#!/usr/bin/env bash
# Builds the plugin into <game>/BepInEx/plugins/SilentDungeon.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/common.sh
source "$REPO/scripts/common.sh"

if ! command -v dotnet >/dev/null; then
    echo "dotnet SDK (6.0 or newer) not found." >&2
    exit 1
fi
if [[ ! -f "$GAME_DIR/BepInEx/interop/TED.Runtime.dll" ]]; then
    echo "Missing $GAME_DIR/BepInEx/interop/." >&2
    echo "Run scripts/install-bepinex.sh, then launch the game once." >&2
    exit 1
fi

dotnet build "$REPO/src/SilentDungeon.csproj" -c Release -p:GameDir="$GAME_DIR"
