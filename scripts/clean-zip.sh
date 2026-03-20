#!/bin/bash
# Öpfelschäler: clean-zip
# Creates a zip file from a directory, excluding macOS metadata junk.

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

if [ $# -eq 0 ]; then
    echo "$EMOJI clean-zip — Zip a folder without macOS junk"
    echo ""
    echo "Usage: clean-zip <folder> [output.zip]"
    exit 1
fi

SOURCE="${1%/}"

[ -d "$SOURCE" ] || error_exit "Not a directory: $SOURCE"

BASENAME="$(basename "$SOURCE")"
PARENT="$(cd "$(dirname "$SOURCE")" && pwd)"
OUTPUT="${2:-$PARENT/$BASENAME.zip}"

# Warn before overwriting
if [ -f "$OUTPUT" ]; then
    echo "$EMOJI $(basename "$OUTPUT") already exists."
    read -rp "Overwrite? [y/N] " REPLY
    [[ "$REPLY" =~ ^[Yy]$ ]] || { echo "Aborted — zip untouched."; exit 0; }
    rm "$OUTPUT"
fi

echo "$EMOJI Peeling junk and zipping $BASENAME ..."

cd "$PARENT"

zip -r "$OUTPUT" "$BASENAME" \
    -x "$BASENAME/.DS_Store" \
    -x "$BASENAME/**/.DS_Store" \
    -x "$BASENAME/__MACOSX/*" \
    -x "$BASENAME/**/__MACOSX/*" \
    -x "$BASENAME/._*" \
    -x "$BASENAME/**/._*" \
    -x "$BASENAME/.Spotlight-V100/*" \
    -x "$BASENAME/**/.Spotlight-V100/*" \
    -x "$BASENAME/.Trashes/*" \
    -x "$BASENAME/**/.Trashes/*" \
    -x "$BASENAME/.fseventsd/*" \
    -x "$BASENAME/**/.fseventsd/*" \
    -x "$BASENAME/Thumbs.db" \
    -x "$BASENAME/**/Thumbs.db" \
    -x "$BASENAME/.AppleDouble/*" \
    -x "$BASENAME/**/.AppleDouble/*" \
    -x "$BASENAME/.LSOverride" \
    -x "$BASENAME/**/.LSOverride" \
    -x "$BASENAME/.TemporaryItems/*" \
    -x "$BASENAME/**/.TemporaryItems/*" \
    -x "$BASENAME/.apdisk" \
    -x "$BASENAME/**/.apdisk" \
    > /dev/null

SIZE=$(du -h "$OUTPUT" | cut -f1 | xargs)
MSG="Clean zip ready: $BASENAME.zip ($SIZE)"
notify "$MSG"
echo "$EMOJI $MSG"
