#!/usr/bin/env bash
# Runs install-bepinex.sh / uninstall.sh against a fake game folder.
# Downloads BepInEx (~75 MB) unless it is already cached.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "ok: $*"; }

GAME="$WORK/ENDLESS Dungeon"
mkdir -p "$GAME"
touch "$GAME/ENDLESS Dungeon.exe"
export GAME_DIR="$GAME"

"$REPO/scripts/install-bepinex.sh" >/dev/null
[[ -f "$GAME/winhttp.dll" && -f "$GAME/BepInEx/core/BepInEx.Core.dll" ]] || fail "install"
[[ -d "$GAME/BepInEx/plugins" && -f "$GAME/.silent-dungeon-bepinex-files" ]] || fail "install record"
pass "install"

"$REPO/scripts/install-bepinex.sh" | grep -q "already installed" || fail "second install not skipped"
pass "install is idempotent"

mkdir -p "$GAME/BepInEx/plugins/SilentDungeon"
touch "$GAME/BepInEx/plugins/SilentDungeon/SilentDungeon.dll"
"$REPO/scripts/uninstall.sh" >/dev/null
[[ ! -e "$GAME/BepInEx/plugins/SilentDungeon" && -f "$GAME/winhttp.dll" ]] || fail "plugin only uninstall"
pass "plugin only uninstall"

"$REPO/scripts/uninstall.sh" --all >/dev/null
[[ ! -e "$GAME/BepInEx" && ! -e "$GAME/winhttp.dll" && ! -e "$GAME/dotnet" ]] || fail "full uninstall"
[[ ! -e "$GAME/.silent-dungeon-bepinex-files" && -f "$GAME/ENDLESS Dungeon.exe" ]] || fail "full uninstall left wrong files"
pass "full uninstall"

FAKE_REPO="$WORK/repo"
mkdir -p "$FAKE_REPO/scripts"
cp "$REPO/scripts/common.sh" "$FAKE_REPO/scripts/"
printf '"%s/"\n' "$GAME" > "$FAKE_REPO/.game-dir"
RESOLVED="$(env -u GAME_DIR bash -c 'source "$1/scripts/common.sh"; echo "$GAME_DIR"' _ "$FAKE_REPO" </dev/null)"
[[ "$RESOLVED" == "$GAME" ]] || fail "saved .game-dir not read (got '$RESOLVED')"
pass "reads saved .game-dir"

cat > "$WORK/CHANGELOG.md" <<'EOF'
## [Unreleased]

## [1.2.0] - 2027-01-01

### Fixed
- thing

[Unreleased]: https://example.invalid
EOF
[[ "$("$REPO/scripts/changelog-section.sh" 1.2.0 "$WORK/CHANGELOG.md")" == $'### Fixed\n- thing' ]] || fail "changelog section"
! "$REPO/scripts/changelog-section.sh" 1.3.0 "$WORK/CHANGELOG.md" 2>/dev/null || fail "missing version accepted"
pass "changelog-section"

echo "all script tests passed"
