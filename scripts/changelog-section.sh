#!/usr/bin/env bash
# Prints the CHANGELOG.md entries for a version, without its "## [x.y.z] - date" heading.
# Fails if the version has no dated section or the section is empty.
# usage: changelog-section.sh <version> [CHANGELOG.md]
set -euo pipefail

VERSION="${1:?usage: changelog-section.sh <version> [CHANGELOG.md]}"
FILE="${2:-$(cd "$(dirname "$0")/.." && pwd)/CHANGELOG.md}"

SECTION="$(awk -v v="$VERSION" '
    /^## \[/ { found = (index($0, "## [" v "] - ") == 1); next }
    /^\[[^]]+\]: / { found = 0 }
    found { line[++n] = $0; if ($0 ~ /[^[:space:]]/) { if (!first) first = n; last = n } }
    END { for (i = first; first && i <= last; i++) print line[i] }
' "$FILE")"

if [[ -z "${SECTION//[[:space:]]/}" ]]; then
    echo "No entries for $VERSION in $FILE." >&2
    echo "Move the [Unreleased] entries under '## [$VERSION] - $(date +%F)'." >&2
    exit 1
fi

printf '%s\n' "$SECTION"
