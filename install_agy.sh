#!/usr/bin/env bash
#
# install_agy.sh
# Download and install Google Antigravity CLI (agy).
# Documentation: https://antigravity.google/docs/getting-started
#

set -euo pipefail

rm -f "$HOME/.local/bin/agy"

curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- "$@"
