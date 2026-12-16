#!/usr/bin/env bash
#
# install_krita.sh
# Install Krita via APT on Ubuntu/Debian/KDE neon systems.
# Website: https://krita.org/
#

set -euo pipefail

sudo apt update
sudo apt install -y krita
