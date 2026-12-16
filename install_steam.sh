#!/usr/bin/env bash
#
# install_steam.sh
# Download and install Valve's official Steam .deb launcher and 32-bit/64-bit
# runtime dependencies on Ubuntu/Debian/KDE neon systems.
# Website: https://store.steampowered.com/about/
#

set -euo pipefail

STEAM_DEB_URL="https://cdn.fastly.steamstatic.com/client/installer/steam.deb"

echo "==> Enabling 32-bit (i386) architecture..."
sudo dpkg --add-architecture i386
sudo apt update

if ! command -v curl >/dev/null 2>&1; then
    echo "==> Installing curl..."
    sudo apt install -y curl
fi

TMP_DIR=$(mktemp -d -t steam-install.XXXXXX)
chmod 755 "$TMP_DIR"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

DEB_FILE="$TMP_DIR/steam_latest.deb"

echo "==> Downloading Valve's official Steam installer..."
curl -fsSL "$STEAM_DEB_URL" -o "$DEB_FILE"

echo "==> Installing steam-launcher..."
sudo apt install -y "$DEB_FILE"

echo "==> Syncing Valve's APT repository and installing Steam runtime libraries..."
sudo apt update
sudo apt install -y steam-libs-amd64 steam-libs-i386

echo "==> Steam installation complete!"
