#!/usr/bin/env bash
#
# setup_dotfiles.sh
# Fetch and install personal dotfiles.
# Repository: https://github.com/HeapHeapHooray/personal-dotfiles
#

set -euo pipefail

curl -fsSL https://raw.githubusercontent.com/HeapHeapHooray/personal-dotfiles/main/install.sh | sh -s -- --no-backup "$@"
