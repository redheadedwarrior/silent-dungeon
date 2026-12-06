#!/usr/bin/env bash
# Builds dist/SilentDungeon-<version>.zip, laid out to unzip into the game folder:
#   BepInEx/plugins/SilentDungeon/SilentDungeon.dll (+ README.md, CHANGELOG.md, LICENSE)
# --dirty allows building with uncommitted changes.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/common.sh
source "$REPO/scripts/common.sh"

if ! command -v dotnet >/dev/null; then
    echo "dotnet SDK (6.0 or newer) not found." >&2
    exit 1
fi
if ! command -v zip >/dev/null; then
    echo "zip not found." >&2
    exit 1
fi
if [[ ! -f "$GAME_DIR/BepInEx/interop/TED.Runtime.dll" ]]; then
    echo "Missing $GAME_DIR/BepInEx/interop/." >&2
    echo "Run scripts/install-bepinex.sh, then launch the game once." >&2
    exit 1
fi

if [[ "${1:-}" != "--dirty" && -n "$(git -C "$REPO" status --porcelain)" ]]; then
    echo "Uncommitted changes; commit them or pass --dirty." >&2
    exit 1
fi

VERSION="$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' "$REPO/src/SilentDungeon.csproj")"
PLUGIN_VERSION="$(sed -n 's/.*const string Version = "\(.*\)";.*/\1/p' "$REPO/src/Plugin.cs")"
if [[ -z "$VERSION" || "$VERSION" != "$PLUGIN_VERSION" ]]; then
    echo "Version mismatch: SilentDungeon.csproj=$VERSION, Plugin.cs=$PLUGIN_VERSION" >&2
    exit 1
fi
"$REPO/scripts/changelog-section.sh" "$VERSION" >/dev/null

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
PLUGIN_DIR="$STAGE/pkg/BepInEx/plugins/SilentDungeon"
mkdir -p "$PLUGIN_DIR" "$REPO/dist"

dotnet build "$REPO/src/SilentDungeon.csproj" -c Release \
    -p:GameDir="$GAME_DIR" -p:InstallToGame=false -o "$STAGE/bin"

cp "$STAGE/bin/SilentDungeon.dll" "$PLUGIN_DIR/"
cp "$REPO/README.md" "$REPO/CHANGELOG.md" "$PLUGIN_DIR/"
[[ -f "$REPO/LICENSE" ]] && cp "$REPO/LICENSE" "$PLUGIN_DIR/"

ZIP="$REPO/dist/SilentDungeon-$VERSION.zip"
rm -f "$ZIP"
(cd "$STAGE/pkg" && zip -qrX "$ZIP" BepInEx)

echo
unzip -l "$ZIP"
echo
echo "SHA256: $(sha256_of "$ZIP")  $(basename "$ZIP")"
