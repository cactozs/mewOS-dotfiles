#!/usr/bin/env bash
# Cheap structural check that needs no Qt: every quoted import in a tracked
# QML file must point at a directory or file that exists in the repo.
#
# Quickshell imports (import QtQuick, import Quickshell.Wayland) are module
# names, never quoted, so they are ignored here on purpose.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

fail=0
checked=0

while IFS= read -r file; do
    dir=$(dirname "$file")
    while IFS= read -r imp; do
        [ -z "$imp" ] && continue
        checked=$((checked + 1))

        case "$imp" in
            /*) target="$imp" ;;
            *) target="$dir/$imp" ;;
        esac

        if [ -d "$target" ] || [ -f "$target" ] || [ -f "$target.qml" ]; then
            continue
        fi

        echo "missing import: $file -> \"$imp\"" >&2
        fail=1
    done < <(sed -n 's/^[[:space:]]*import[[:space:]][[:space:]]*"\([^"]*\)".*/\1/p' "$file")
done < <(git ls-files '*.qml')

if [ "$fail" -ne 0 ]; then
    echo "FAILED: broken relative imports" >&2
    exit 1
fi

echo "ok: $checked relative imports resolve"
