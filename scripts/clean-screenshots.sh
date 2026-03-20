#!/bin/bash
# Öpfelschäler: clean-screenshots
# Renames macOS screenshots from "Screenshot 2026-03-19 at 14.32.05.png"
# to "screenshot-2026-03-19-143205.png".

set -euo pipefail

EMOJI="🍎🔪"

notify() {
    osascript -e "display notification \"$1\" with title \"Öpfelschäler\"" 2>/dev/null || true
}

error_exit() {
    notify "❌ $1"
    echo "$EMOJI Error: $1" >&2
    exit 1
}

PREFIX="screenshot"
QUICK_ACTION=false
TARGET=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --prefix) [ -n "${2:-}" ] || error_exit "--prefix requires a value"; PREFIX="$2"; shift 2 ;;
        --quick-action) QUICK_ACTION=true; shift ;;
        -*) error_exit "Unknown option: $1" ;;
        *) TARGET="$1"; shift ;;
    esac
done

if [ -z "$TARGET" ]; then
    echo "$EMOJI clean-screenshots — Peel ugly screenshot names into shape"
    echo ""
    echo "Usage: clean-screenshots <folder> [--prefix name]"
    echo "  --prefix   Custom prefix (default: screenshot)"
    exit 1
fi

[ -d "$TARGET" ] || error_exit "Not a directory: $TARGET"

COUNT=0
SKIPPED=0

# Match macOS screenshot pattern: "Screenshot YYYY-MM-DD at HH.MM.SS.ext"
# Also handles: "Screenshot YYYY-MM-DD at HH.MM.SS (N).ext" for duplicates
for f in "$TARGET"/Screenshot\ *.{png,jpg,jpeg,gif,tiff,bmp,webp,heic} 2>/dev/null; do
    [ -f "$f" ] || continue

    BASENAME="$(basename "$f")"

    # Extract date and time from filename
    if [[ "$BASENAME" =~ ^Screenshot[[:space:]]([0-9]{4}-[0-9]{2}-[0-9]{2})[[:space:]]at[[:space:]]([0-9]{2})\.([0-9]{2})\.([0-9]{2})(.*)\.([a-zA-Z]+)$ ]]; then
        DATE="${BASH_REMATCH[1]}"
        HOUR="${BASH_REMATCH[2]}"
        MIN="${BASH_REMATCH[3]}"
        SEC="${BASH_REMATCH[4]}"
        SUFFIX="${BASH_REMATCH[5]}"  # e.g., " (2)" for duplicates
        EXT="${BASH_REMATCH[6]}"

        # Build new name
        NEWNAME="${PREFIX}-${DATE}-${HOUR}${MIN}${SEC}"

        # Handle duplicate suffix
        if [ -n "$SUFFIX" ]; then
            DUP=$(echo "$SUFFIX" | grep -o '[0-9]*' || echo "")
            [ -n "$DUP" ] && NEWNAME="${NEWNAME}-${DUP}"
        fi

        NEWNAME="${NEWNAME}.${EXT,,}"  # lowercase extension
        NEWPATH="$TARGET/$NEWNAME"

        # Avoid overwriting
        if [ -f "$NEWPATH" ] && [ "$f" != "$NEWPATH" ]; then
            echo "  Skipped (exists): $BASENAME" >&2
            ((SKIPPED++))
            continue
        fi

        mv "$f" "$NEWPATH"
        echo "  Peeled: $BASENAME → $NEWNAME"
        ((COUNT++))
    fi
done

if [ "$COUNT" -eq 0 ] && [ "$SKIPPED" -eq 0 ]; then
    MSG="No macOS screenshots found to peel"
elif [ "$COUNT" -eq 0 ]; then
    MSG="$SKIPPED screenshot(s) skipped — clean names already exist"
else
    MSG="Peeled $COUNT screenshot name(s) into shape"
    [ "$SKIPPED" -gt 0 ] && MSG="$MSG ($SKIPPED skipped)"
fi

[ "$QUICK_ACTION" = true ] && notify "$MSG"
echo "$EMOJI $MSG"
