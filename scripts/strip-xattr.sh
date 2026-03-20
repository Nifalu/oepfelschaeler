#!/bin/bash
# Öpfelschäler: strip-xattr
# Removes extended attributes and quarantine flags from files and folders.

set -euo pipefail

EMOJI="🍎🔪"
TARGETS=()

notify() {
    osascript -e "display notification \"$1\" with title \"Öpfelschäler\"" 2>/dev/null || true
}

error_exit() {
    notify "❌ $1"
    echo "$EMOJI Error: $1" >&2
    exit 1
}

QUICK_ACTION=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --quick-action) QUICK_ACTION=true; shift ;;
        -*) error_exit "Unknown option: $1" ;;
        *) TARGETS+=("$1"); shift ;;
    esac
done

if [ ${#TARGETS[@]} -eq 0 ]; then
    echo "$EMOJI strip-xattr — Peel away extended attributes & quarantine flags"
    echo ""
    echo "Usage: strip-xattr <file-or-folder> [...]"
    exit 1
fi

TOTAL_WITH_ATTRS=0
TOTAL_PROCESSED=0

for TARGET in "${TARGETS[@]}"; do
    if [ ! -e "$TARGET" ]; then
        echo "$EMOJI Warning: $TARGET not found, skipping." >&2
        continue
    fi

    ((TOTAL_PROCESSED++))

    # Count items that actually have extended attributes
    ATTR_COUNT=$(find "$TARGET" \( -type f -o -type d \) -exec sh -c '
        for f; do
            attrs=$(xattr "$f" 2>/dev/null)
            [ -n "$attrs" ] && echo "$f"
        done
    ' _ {} + 2>/dev/null | wc -l | xargs)

    TOTAL_WITH_ATTRS=$((TOTAL_WITH_ATTRS + ATTR_COUNT))

    # Strip all xattrs recursively
    xattr -rc "$TARGET" 2>/dev/null || true
done

if [ "$TOTAL_WITH_ATTRS" -eq 0 ]; then
    MSG="Already clean — no extended attributes found"
else
    MSG="Peeled extended attributes from $TOTAL_WITH_ATTRS item(s)"
fi

[ "$QUICK_ACTION" = true ] && notify "$MSG"
echo "$EMOJI $MSG"
