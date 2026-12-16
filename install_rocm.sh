#!/usr/bin/env bash
#
# install_rocm.sh
# Download amdgpu-install, patch it for KDE neon, and install ROCm/HIP for
# AMD RX 7600 (gfx1102). Optional / hardware-specific script.
#

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root (use: sudo ./install_rocm.sh)"
    exit 1
fi

echo "=== 1. Downloading and installing amdgpu-install ==="
if ! command -v curl >/dev/null 2>&1; then
    apt-get update
    apt-get install -y curl
fi

UBUNTU_CODENAME="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}")"
if [[ -z "$UBUNTU_CODENAME" ]]; then
    echo "Error: Could not determine Ubuntu codename from /etc/os-release." >&2
    exit 1
fi

BASE_URL="https://repo.radeon.com/amdgpu-install/latest/ubuntu/${UBUNTU_CODENAME}"
DEB_NAME="$(curl -fsSL "${BASE_URL}/" | grep -Eo 'amdgpu-install_[^"]+\.deb' | sort -V | tail -n 1)"

if [[ -z "$DEB_NAME" ]]; then
    echo "Error: Could not find an amdgpu-install .deb package at ${BASE_URL}/" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d -t amdgpu-install.XXXXXX)"
chmod 755 "$TMP_DIR"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

DEB_FILE="$TMP_DIR/$DEB_NAME"
echo "Downloading ${BASE_URL}/${DEB_NAME}..."
curl -fsSL "${BASE_URL}/${DEB_NAME}" -o "$DEB_FILE"

apt-get update
apt-get install -y "$DEB_FILE"

echo "=== 2. Patching amdgpu-install for KDE neon ==="
if grep -q 'ubuntu|linuxmint|debian|velinux)' /usr/bin/amdgpu-install; then
    sed -i 's/ubuntu|linuxmint|debian|velinux)/ubuntu|linuxmint|debian|velinux|neon)/' /usr/bin/amdgpu-install
    echo "Added 'neon' to supported distributions in /usr/bin/amdgpu-install."
elif grep -q 'ubuntu|linuxmint|debian|velinux|neon)' /usr/bin/amdgpu-install; then
    echo "amdgpu-install is already patched for KDE neon."
else
    echo "Warning: expected distribution pattern not found in /usr/bin/amdgpu-install." >&2
fi

echo "=== 3. Updating package lists ==="
apt-get update

echo "=== 4. Installing ROCm and HIP for RX 7600 (gfx1102) ==="
amdgpu-install -y \
    --usecase=rocm,hiplibsdk,rocmdev \
    --no-dkms \
    --gfxversion=gfx1102

echo "=== 5. Configuring Environment Variables ==="
cat << 'EOF' > /etc/profile.d/rocm.sh
export ROCM_PATH=/opt/rocm
export PATH="$ROCM_PATH/bin:$PATH"
export LD_LIBRARY_PATH="$ROCM_PATH/lib:${LD_LIBRARY_PATH:-}"
EOF

chmod +x /etc/profile.d/rocm.sh

echo "=== Installation complete! ==="
echo "You can test the installation with:"
echo "  /opt/rocm/bin/rocminfo"
echo "  /opt/rocm/bin/hipconfig --version"
