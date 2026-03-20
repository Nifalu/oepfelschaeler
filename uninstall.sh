#!/bin/bash
# Öpfelschäler Uninstaller
# Removes scripts, Quick Actions, and symlinks.

set -euo pipefail

INSTALL_DIR="$HOME/.opfelschaeler"
SERVICES_DIR="$HOME/Library/Services"

echo "🍎🔪 Öpfelschäler Uninstaller"
echo ""

# Remove symlinks from both possible locations
SCRIPTS=("clean-zip" "clean-drive" "strip-xattr" "fix-names" "clean-screenshots" "gitignore-mac")
for BIN_DIR in "$HOME/.local/bin" "/usr/local/bin"; do
    for NAME in "${SCRIPTS[@]}"; do
        LINK="$BIN_DIR/$NAME"
        if [ -L "$LINK" ] && readlink "$LINK" | grep -q "opfelschaeler"; then
            rm "$LINK"
            echo "  Peeled symlink: $LINK"
        fi
    done
done

# Remove Quick Actions
for workflow in "$SERVICES_DIR"/Öpfelschäler*.workflow; do
    [ -d "$workflow" ] || continue
    rm -rf "$workflow"
    echo "  Peeled: $(basename "$workflow")"
done

# Remove installed scripts
if [ -d "$INSTALL_DIR" ]; then
    rm -rf "$INSTALL_DIR"
    echo "  Peeled: $INSTALL_DIR"
fi

echo ""
echo "🍎 Öpfelschäler has been uninstalled. The apples are unpeeled again! 👋"
