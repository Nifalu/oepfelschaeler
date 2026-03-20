#!/bin/bash
# Öpfelschäler Remote Installer
# Downloads and installs Öpfelschäler without a permanent clone.

set -euo pipefail

REPO="https://github.com/Nifalu/oepfelschaeler.git"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "🍎🔪 Downloading Öpfelschäler ..."
git clone --depth 1 "$REPO" "$TMPDIR" 2>/dev/null || {
    echo "Error: Failed to clone repo. Is git installed?" >&2
    exit 1
}

# Run installer with stdin from terminal (not the curl pipe)
bash "$TMPDIR/install.sh" </dev/tty
