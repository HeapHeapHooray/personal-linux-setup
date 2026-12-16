#!/usr/bin/env bash
#
# install_mpv.sh
# Install MPV media player via APT and set it as the default video player.
# Website: https://mpv.io/
#

set -euo pipefail

sudo apt update
sudo apt install -y mpv

# Set MPV as the default player for common video formats
if command -v xdg-mime >/dev/null 2>&1; then
    VIDEO_MIMES=(
        video/mp4
        video/x-matroska
        video/webm
        video/x-msvideo
        video/quicktime
        video/mpeg
        video/ogg
        video/x-flv
        video/x-ms-wmv
        video/mp2t
    )
    for mime in "${VIDEO_MIMES[@]}"; do
        xdg-mime default mpv.desktop "$mime" || true
    done
fi
