#!/bin/bash
# Öpfelschäler: fix-names
# Normalizes Unicode filenames from NFD (macOS) to NFC (Linux/Windows).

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

APPLY=false
QUICK_ACTION=false
TARGET=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) APPLY=true; shift ;;
        --quick-action) QUICK_ACTION=true; shift ;;
        -*) error_exit "Unknown option: $1" ;;
        *) TARGET="$1"; shift ;;
    esac
done

if [ -z "$TARGET" ]; then
    echo "$EMOJI fix-names — Normalize Unicode filenames (NFD → NFC)"
    echo ""
    echo "Usage: fix-names <folder> [--apply]"
    echo "  --apply    Actually rename (default is dry-run)"
    exit 1
fi

[ -d "$TARGET" ] || error_exit "Not a directory: $TARGET"

# Resolve to absolute path for safety
TARGET="$(cd "$TARGET" && pwd)"
LABEL="$(basename "$TARGET")"

# Safety: refuse to operate on critical system paths
case "$TARGET" in
    /)                    error_exit "Refusing to touch /. That's not an apple, that's the whole tree." ;;
    /System|/System/*)    error_exit "Refusing to touch /System. That's macOS itself!" ;;
    /Library|/Library/*)  error_exit "Refusing to touch /Library. System libraries live here." ;;
    /bin|/sbin|/usr|/usr/*|/private|/private/*)
                          error_exit "Refusing to touch system directory: $TARGET" ;;
esac
home_resolved="$(cd "$HOME" && pwd)"
if [ "$TARGET" = "$home_resolved" ]; then
    error_exit "Refusing to rename across your entire home directory. Pick a subfolder."
fi

# Use convmv if available, otherwise fall back to python3
if command -v convmv &>/dev/null; then
    if [ "$APPLY" = true ]; then
        OUTPUT=$(convmv -r -f utf-8 -t utf-8 --nfc --notest "$TARGET" 2>&1)
    else
        OUTPUT=$(convmv -r -f utf-8 -t utf-8 --nfc "$TARGET" 2>&1)
    fi
    COUNT=$(echo "$OUTPUT" | grep -c "mv " 2>/dev/null || echo 0)
else
    # Python3 fallback
    if [ "$APPLY" = true ]; then
        COUNT=$(python3 -c "
import os, unicodedata, sys

count = 0
target = sys.argv[1]
# Process depth-first so child renames don't break parent paths
entries = []
for root, dirs, files in os.walk(target, topdown=False):
    for name in files + dirs:
        nfc = unicodedata.normalize('NFC', name)
        if name != nfc:
            entries.append((root, name, nfc))

for root, name, nfc in entries:
    src = os.path.join(root, name)
    dst = os.path.join(root, nfc)
    if os.path.exists(dst):
        print(f'  Skipped (target exists): {name}', file=sys.stderr)
    else:
        os.rename(src, dst)
        count += 1
        print(f'  Peeled: {name} → {nfc}')
print(count)
" "$TARGET" 2>&1 | tail -1)
    else
        COUNT=$(python3 -c "
import os, unicodedata, sys

count = 0
target = sys.argv[1]
for root, dirs, files in os.walk(target):
    for name in files + dirs:
        nfc = unicodedata.normalize('NFC', name)
        if name != nfc:
            print(f'  Would peel: {name} → {nfc}')
            count += 1
print(count)
" "$TARGET" 2>&1 | tail -1)
    fi
fi

COUNT=${COUNT//[^0-9]/}
COUNT=${COUNT:-0}

if [ "$COUNT" -eq 0 ]; then
    MSG="All filenames in $LABEL already NFC — nothing to peel"
    [ "$QUICK_ACTION" = true ] && notify "$MSG"
    echo "$EMOJI $MSG"
elif [ "$APPLY" = true ]; then
    MSG="Peeled $COUNT filename(s) from NFD to NFC in $LABEL"
    [ "$QUICK_ACTION" = true ] && notify "$MSG"
    echo "$EMOJI $MSG"
else
    echo "$EMOJI Found $COUNT filename(s) to peel in $LABEL (dry-run):"
    # Re-run to show the list (already printed above by python3/convmv)
    if [ "$QUICK_ACTION" = true ]; then
        REPLY=$(osascript -e "display dialog \"Found $COUNT filename(s) with wonky Unicode in $LABEL. Peel them into shape (NFD → NFC)?\" buttons {\"Cancel\", \"Peel!\"} default button \"Peel!\" with title \"Öpfelschäler\"" 2>/dev/null || echo "")
        if echo "$REPLY" | grep -q "Peel"; then
            exec "$0" "$TARGET" --apply --quick-action
        else
            notify "Peeling cancelled."
        fi
    else
        echo "  Run with --apply to peel for real."
    fi
fi
