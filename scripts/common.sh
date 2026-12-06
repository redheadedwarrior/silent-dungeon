# shellcheck shell=bash
# Sourced by the other scripts. Sets GAME_DIR.
# Order: GAME_DIR environment variable, then .game-dir (saved path), then a prompt.
# Override with: GAME_DIR="/path/to/ENDLESS Dungeon" ./scripts/<script>.sh

GAME_FOLDER="ENDLESS Dungeon"
GAME_DIR_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.game-dir"

# sha256sum on Linux, shasum on macOS
sha256_of() {
    if command -v sha256sum >/dev/null; then
        sha256sum "$1" | cut -d' ' -f1
    else
        shasum -a 256 "$1" | cut -d' ' -f1
    fi
}

is_game_dir() {
    [[ -f "$1/$GAME_FOLDER.exe" ]]
}

# Strips surrounding quotes, a leading ~ and trailing slashes from a pasted path
clean_path() {
    local p="$1"
    p="${p#"${p%%[![:space:]]*}"}"
    p="${p%"${p##*[![:space:]]}"}"
    p="${p#[\"\']}"
    p="${p%[\"\']}"
    [[ "$p" == "~"* ]] && p="$HOME${p:1}"
    while [[ "$p" == */ && "$p" != "/" ]]; do p="${p%/}"; done
    echo "$p"
}

prompt_game_dir() {
    local input
    if [[ ! -t 0 ]]; then
        echo "Game folder not set. Set GAME_DIR=\"/path/to/$GAME_FOLDER\" or run this script in a terminal." >&2
        exit 1
    fi
    while true; do
        echo "Enter the path to your $GAME_FOLDER folder (the one containing '$GAME_FOLDER.exe')." >&2
        read -r -p "Path: " input
        input="$(clean_path "$input")"
        if is_game_dir "$input"; then
            GAME_DIR="$input"
            return 0
        fi
        echo "'$GAME_FOLDER.exe' not found in: $input" >&2
    done
}

if [[ -z "${GAME_DIR:-}" ]]; then
    if [[ -f "$GAME_DIR_FILE" ]]; then
        GAME_DIR="$(clean_path "$(head -n 1 "$GAME_DIR_FILE")")"
        if ! is_game_dir "$GAME_DIR"; then
            echo "Saved game folder is no longer valid: $GAME_DIR" >&2
            prompt_game_dir
            printf '%s\n' "$GAME_DIR" > "$GAME_DIR_FILE"
            echo "Saved to $GAME_DIR_FILE" >&2
        fi
    else
        prompt_game_dir
        printf '%s\n' "$GAME_DIR" > "$GAME_DIR_FILE"
        echo "Saved to $GAME_DIR_FILE" >&2
    fi
fi

GAME_DIR="$(clean_path "$GAME_DIR")"
if ! is_game_dir "$GAME_DIR"; then
    echo "'$GAME_FOLDER.exe' not found in: $GAME_DIR" >&2
    exit 1
fi
export GAME_DIR
