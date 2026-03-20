#!/bin/bash
# Öpfelschäler: gitignore-mac
# Generates or appends macOS-specific entries to .gitignore.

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

QUICK_ACTION=false
TARGET=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --quick-action) QUICK_ACTION=true; shift ;;
        -*) error_exit "Unknown option: $1" ;;
        *) TARGET="$1"; shift ;;
    esac
done

if [ -z "$TARGET" ]; then
    echo "$EMOJI gitignore-mac — Add macOS junk entries to .gitignore"
    echo ""
    echo "Usage: gitignore-mac <project-folder>"
    exit 1
fi

[ -d "$TARGET" ] || error_exit "Not a directory: $TARGET"

LABEL="$(basename "$TARGET")"
GITIGNORE="$TARGET/.gitignore"
MARKER="# --- Öpfelschäler: macOS ---"

BLOCK="$MARKER
.DS_Store
._*
.Spotlight-V100
.Trashes
.fseventsd
.AppleDouble
.LSOverride
Icon?
*.icloud
# --- /Öpfelschäler ---"

if [ -f "$GITIGNORE" ]; then
    # Check if block already exists
    if grep -qF "$MARKER" "$GITIGNORE"; then
        MSG="Already peeled — macOS block present in $LABEL/.gitignore"
        [ "$QUICK_ACTION" = true ] && notify "$MSG"
        echo "$EMOJI $MSG"
        exit 0
    fi

    # Append with a blank line separator
    printf '\n%s\n' "$BLOCK" >> "$GITIGNORE"
    MSG="Peeled macOS entries into $LABEL/.gitignore"
else
    printf '%s\n' "$BLOCK" > "$GITIGNORE"
    MSG="Created $LABEL/.gitignore with macOS peels"
fi

[ "$QUICK_ACTION" = true ] && notify "$MSG"
echo "$EMOJI $MSG"
