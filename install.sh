#!/bin/bash
# Öpfelschäler Installer
# Copies scripts and Quick Actions to their proper locations.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.opfelschaeler"
SCRIPTS_SRC="$SCRIPT_DIR/scripts"
WORKFLOWS_SRC="$SCRIPT_DIR/quickactions"
SERVICES_DIR="$HOME/Library/Services"

echo "🍎🔪 Öpfelschäler Installer"
echo ""

# Install scripts
echo "Installing scripts to $INSTALL_DIR/scripts/ ..."
mkdir -p "$INSTALL_DIR/scripts"
cp "$SCRIPTS_SRC"/*.sh "$INSTALL_DIR/scripts/"
chmod +x "$INSTALL_DIR/scripts/"*.sh

# Copy uninstaller
cp "$SCRIPT_DIR/uninstall.sh" "$INSTALL_DIR/uninstall.sh"
chmod +x "$INSTALL_DIR/uninstall.sh"

# Install Quick Actions
echo "Installing Quick Actions to $SERVICES_DIR/ ..."
mkdir -p "$SERVICES_DIR"
for workflow in "$WORKFLOWS_SRC"/*.workflow; do
    NAME="$(basename "$workflow")"
    # Remove existing version
    [ -d "$SERVICES_DIR/$NAME" ] && rm -rf "$SERVICES_DIR/$NAME"
    cp -R "$workflow" "$SERVICES_DIR/$NAME"
done

# Optionally symlink to PATH
BIN_DIR="$HOME/.local/bin"
echo ""
read -rp "Add CLI commands to $BIN_DIR? [y/N] " REPLY
if [[ "$REPLY" =~ ^[Yy]$ ]]; then
    echo "Symlinking CLI tools to $BIN_DIR/ ..."
    mkdir -p "$BIN_DIR"
    for script in "$INSTALL_DIR/scripts/"*.sh; do
        NAME="$(basename "$script" .sh)"
        ln -sf "$script" "$BIN_DIR/$NAME"
        echo "  $NAME → $script"
    done

    # Check if ~/.local/bin is in PATH
    if ! echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
        echo ""
        echo "⚠️  $BIN_DIR is not in your PATH."
        echo "Add this to your ~/.zshrc (or ~/.bashrc):"
        echo ""
        echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    fi
fi

echo ""
echo "Done! Öpfelschäler is installed."
echo ""
echo "CLI usage:    ~/.opfelschaeler/scripts/clean-zip.sh <folder>"
echo "Quick Actions: Right-click in Finder → Quick Actions → Öpfelschäler ..."
echo "Uninstall:     ~/.opfelschaeler/uninstall.sh"
echo ""
echo "⚠️  Enable Quick Actions: System Settings → General → Login Items & Extensions → Finder"
echo "   Toggle on the Öpfelschäler actions, then they'll appear in Finder's right-click menu."
