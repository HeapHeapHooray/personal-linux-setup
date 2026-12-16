#!/usr/bin/env bash
#
# install_playstream.sh
# Download and install playstream.
# Repository: https://github.com/HeapHeapHooray/playstream
#

set -euo pipefail

curl -fsSL https://raw.githubusercontent.com/HeapHeapHooray/playstream/main/setup.sh | bash -s -- "$@"
