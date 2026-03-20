#!/bin/bash
# Öpfelschäler: clean-drive
# Removes macOS metadata junk from external drives or any directory.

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

# Safety: refuse to operate on critical system paths
check_safe_path() {
    local resolved
    resolved="$(cd "$1" 2>/dev/null && pwd)" || error_exit "Cannot resolve path: $1"

    case "$resolved" in
        /)                    error_exit "Refusing to clean /. That's not an apple, that's the whole tree." ;;
        /System|/System/*)    error_exit "Refusing to clean /System. That's macOS itself!" ;;
        /Library|/Library/*)  error_exit "Refusing to clean /Library. System libraries live here." ;;
        /bin|/sbin|/usr|/usr/*|/private|/private/*)
                              error_exit "Refusing to clean system directory: $resolved" ;;
    esac

    # Block $HOME root — too broad
    local home_resolved
    home_resolved="$(cd "$HOME" && pwd)"
    if [ "$resolved" = "$home_resolved" ]; then
        error_exit "Refusing to clean your entire home directory. Pick a subfolder instead."
    fi
}

SKIP_CONFIRM=false
QUICK_ACTION=false
TARGET=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --yes|-y) SKIP_CONFIRM=true; shift ;;
        --quick-action) QUICK_ACTION=true; SKIP_CONFIRM=true; shift ;;
        -*) error_exit "Unknown option: $1" ;;
        *) TARGET="$1"; shift ;;
    esac
done

if [ -z "$TARGET" ]; then
    echo "$EMOJI clean-drive — Peel macOS junk from drives & folders"
    echo ""
    echo "Usage: clean-drive <path> [--yes]"
    echo "  --yes    Skip confirmation (for scripting)"
    exit 1
fi

[ -d "$TARGET" ] || error_exit "Not a directory: $TARGET"
check_safe_path "$TARGET"

LABEL="$(basename "$TARGET")"

# Collect junk files — use -print0 / null-delimited for safety
JUNK_LIST=$(mktemp)
trap 'rm -f "$JUNK_LIST"' EXIT

find "$TARGET" \( \
    -name ".DS_Store" -o \
    -name "._*" -o \
    -name ".Spotlight-V100" -o \
    -name ".Trashes" -o \
    -name ".fseventsd" -o \
    -name ".TemporaryItems" -o \
    -name ".apdisk" -o \
    -name ".AppleDouble" -o \
    -name ".LSOverride" \
    \) -prune -print 2>/dev/null > "$JUNK_LIST" || true

COUNT=$(grep -c . "$JUNK_LIST" 2>/dev/null || echo 0)

if [ "$COUNT" -eq 0 ]; then
    MSG="Already clean — nothing to peel from $LABEL"
    [ "$QUICK_ACTION" = true ] && notify "$MSG"
    echo "$EMOJI $MSG"
    exit 0
fi

if [ "$SKIP_CONFIRM" = false ]; then
    echo "$EMOJI Found $COUNT apple peel(s) to strip from $LABEL:"
    echo ""
    head -50 "$JUNK_LIST" | sed 's/^/  /'
    [ "$COUNT" -gt 50 ] && echo "  ... and $((COUNT - 50)) more"
    echo ""
    read -rp "Peel them away? [y/N] " REPLY
    [[ "$REPLY" =~ ^[Yy]$ ]] || { echo "Aborted. The peels remain."; exit 0; }
fi

# Delete
DELETED=0
ERRORS=0
while IFS= read -r f; do
    [ -z "$f" ] && continue
    if [ -d "$f" ]; then
        rm -rf "$f" 2>/dev/null && ((DELETED++)) || ((ERRORS++))
    else
        rm -f "$f" 2>/dev/null && ((DELETED++)) || ((ERRORS++))
    fi
done < "$JUNK_LIST"

MSG="Peeled $DELETED junk item(s) from $LABEL"
[ "$ERRORS" -gt 0 ] && MSG="$MSG ($ERRORS skipped — permission denied)"
[ "$QUICK_ACTION" = true ] && notify "$MSG"
echo "$EMOJI $MSG"
