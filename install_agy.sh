#!/usr/bin/env bash
#
# install_agy.sh
# Download and install Google Antigravity CLI (agy).
# Documentation: https://antigravity.google/docs/getting-started
#

set -euo pipefail

curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- "$@"
