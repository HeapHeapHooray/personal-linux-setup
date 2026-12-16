#!/usr/bin/env bash
#
# install_qbittorrent.sh
# Install qBittorrent from the official stable PPA on Ubuntu/KDE neon systems.
# Website: https://www.qbittorrent.org/
#

set -euo pipefail

if ! command -v add-apt-repository >/dev/null 2>&1; then
    sudo apt update
    sudo apt install -y software-properties-common
fi

sudo add-apt-repository -y ppa:qbittorrent-team/qbittorrent-stable
sudo apt update
sudo apt install -y qbittorrent
