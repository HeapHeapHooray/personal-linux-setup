#!/usr/bin/env bash
#
# install_everything.sh
# Complete setup script for personal Linux environment.
# Repository: https://github.com/HeapHeapHooray/personal-linux-setup
#

set -euo pipefail

AUTO_LOGOUT=true
MAX_RETRIES="${MAX_RETRIES:-3}"
RETRY_DELAY="${RETRY_DELAY:-5}"

print_usage() {
    cat <<EOF
Usage: $(basename "${0:-install_everything.sh}") [OPTIONS]

Complete setup script for personal Linux environment.

Options:
  -r, --retries <N>          Number of times to rerun a failing installer script (default: 3)
      --retry-delay <SECS>   Seconds to wait between retries (default: 5)
      --no-logout            Skip automatic logout when installation finishes
  -h, --help                 Show this help message

Environment variables:
  MAX_RETRIES                Same as --retries (overridden by CLI flag)
  RETRY_DELAY                Same as --retry-delay (overridden by CLI flag)
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-logout)
            AUTO_LOGOUT=false
            shift
            ;;
        -r|--retries)
            if [[ -z "${2:-}" ]]; then
                echo "Error: $1 requires a non-negative integer." >&2
                exit 1
            fi
            MAX_RETRIES="$2"
            shift 2
            ;;
        --retries=*)
            MAX_RETRIES="${1#*=}"
            shift
            ;;
        --retry-delay)
            if [[ -z "${2:-}" ]]; then
                echo "Error: $1 requires a non-negative integer." >&2
                exit 1
            fi
            RETRY_DELAY="$2"
            shift 2
            ;;
        --retry-delay=*)
            RETRY_DELAY="${1#*=}"
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            print_usage >&2
            exit 1
            ;;
    esac
done

if ! [[ "$MAX_RETRIES" =~ ^[0-9]+$ ]]; then
    echo "Error: MAX_RETRIES/--retries must be a non-negative integer (got '$MAX_RETRIES')." >&2
    exit 1
fi

if ! [[ "$RETRY_DELAY" =~ ^[0-9]+$ ]]; then
    echo "Error: RETRY_DELAY/--retry-delay must be a non-negative integer (got '$RETRY_DELAY')." >&2
    exit 1
fi

# Determine repository base and local script directory if executed from a cloned repository
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd || echo "")"
fi
REMOTE_REPO_BASE="https://raw.githubusercontent.com/HeapHeapHooray/personal-linux-setup/refs/heads/main"

run_installer() {
    local script_name="$1"
    local local_script="${SCRIPT_DIR:+$SCRIPT_DIR/$script_name}"
    local remote_url="$REMOTE_REPO_BASE/$script_name"
    local attempt=0
    local max_attempts=$((MAX_RETRIES + 1))
    local exit_code=0

    while true; do
        attempt=$((attempt + 1))

        echo ""
        echo "=================================================="
        if (( attempt == 1 )); then
            echo "==> Running $script_name..."
        else
            echo "==> Retrying $script_name (retry $((attempt - 1))/$MAX_RETRIES)..."
        fi
        echo "=================================================="

        exit_code=0
        if [[ -n "${local_script:-}" && -f "$local_script" ]]; then
            echo "--> Found local script, executing $local_script..."
            bash "$local_script" || exit_code=$?
        else
            echo "--> Downloading and executing from remote repository..."
            curl -fsSL "$remote_url" | bash -s || exit_code=$?
        fi

        if (( exit_code == 0 )); then
            return 0
        fi

        if (( exit_code == 130 )); then
            echo "Interrupted while running $script_name." >&2
            return "$exit_code"
        fi

        if (( attempt >= max_attempts )); then
            echo "Error: $script_name failed after $attempt attempt(s) ($MAX_RETRIES retry/retries, exit code: $exit_code)." >&2
            return "$exit_code"
        fi

        echo "Warning: $script_name failed with exit code $exit_code. Retrying in ${RETRY_DELAY}s (retry $attempt/$MAX_RETRIES)..." >&2
        if (( RETRY_DELAY > 0 )); then
            sleep "$RETRY_DELAY"
        fi
    done
}

ensure_local_bin() {
    local local_dir="$HOME/.local"
    local bin_dir="$local_dir/bin"
    local uid gid
    uid="$(id -u)"
    gid="$(id -g)"

    if [[ "$uid" -eq 0 ]]; then
        mkdir -p "$bin_dir"
        return 0
    fi

    if [[ -e "$local_dir" ]] && {
        [[ ! -r "$local_dir" || ! -w "$local_dir" || ! -x "$local_dir" ]] \
            || [[ "$(stat -c '%u' "$local_dir" 2>/dev/null || echo "")" != "$uid" ]]
    }; then
        echo "--> Fixing ownership and permissions on $local_dir..."
        sudo chown "${uid}:${gid}" "$local_dir"
        sudo chmod u+rwx "$local_dir"
    fi

    if [[ ! -d "$bin_dir" ]]; then
        mkdir -p "$bin_dir" 2>/dev/null || sudo mkdir -p "$bin_dir"
    fi

    if [[ ! -r "$bin_dir" || ! -w "$bin_dir" || ! -x "$bin_dir" ]] \
        || [[ "$(stat -c '%u' "$bin_dir" 2>/dev/null || echo "")" != "$uid" ]] \
        || [[ -n "$(find "$bin_dir" -maxdepth 1 ! -user "$uid" -print -quit 2>/dev/null || true)" ]]; then
        echo "--> Fixing ownership and permissions on $bin_dir..."
        sudo chown -R "${uid}:${gid}" "$bin_dir"
        sudo chmod u+rwx "$bin_dir"
    fi
}

echo "=================================================="
echo "==> Starting Personal Linux Setup"
echo "=================================================="

# Ensure ~/.local/bin exists and is owned/writable by the current user before anything else runs
ensure_local_bin

# Step 1: Update package list and install core prerequisites
echo ""
echo "==> [1/9] Updating APT repositories and installing prerequisites..."
sudo apt update
sudo apt install -y curl wget tar unzip git

# Step 2: Run modular application installers
echo ""
echo "==> [2/9] Running standalone application installers..."
run_installer "install_google_chrome.sh"
# run_installer "install_quickemu.sh"
run_installer "install_portablemc.sh"
run_installer "install_minecraft_mod_manager.sh"
run_installer "install_mimo.sh"
run_installer "install_agy.sh"
run_installer "install_krita.sh"
run_installer "install_steam.sh"
run_installer "install_qbittorrent.sh"
run_installer "install_mpv.sh"
run_installer "install_playstream.sh"
run_installer "install_eternal_summer.sh"

# Step 3: Install favorite terminal utilities via APT
echo ""
echo "==> [3/9] Installing favorite CLI packages..."
sudo apt install -y neofetch ncdu htop btop trash-cli

# Step 4: Configure safe file deletion alias
echo ""
echo "==> [4/9] Configuring trash-cli alias..."
if ! grep -q 'alias rm=' ~/.bashrc 2>/dev/null; then
    echo "alias rm=trash-put" >> ~/.bashrc
    echo "--> Added 'alias rm=trash-put' to ~/.bashrc"
else
    echo "--> Alias for 'rm' already present in ~/.bashrc"
fi

# Step 5: Ensure ~/.local/bin is in PATH
if ! grep -q 'PATH=.*\.local/bin' ~/.bashrc 2>/dev/null; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
    echo "--> Added ~/.local/bin to PATH in ~/.bashrc"
fi
export PATH="$HOME/.local/bin:$PATH"

# Step 6: Install uv and Python tools
echo ""
echo "==> [5/9] Setting up uv (Python package installer)..."
if ! command -v uv >/dev/null 2>&1; then
    echo "--> Installing uv via official Astral installer..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
else
    echo "--> uv is already installed: $(command -v uv)"
fi

echo ""
echo "==> [6/9] Installing Python CLI tools via uv..."
uv tool install konsave
uv tool install mozapp

echo ""
echo "==> [7/9] Setting up Minecraft..."
run_installer "setup_minecraft.sh"

echo ""
echo "==> [8/9] Setting up customization..."
run_installer "install_shadowcandii.sh"
run_installer "install_wallpapers.sh"
run_installer "setup_dotfiles.sh"

echo ""
echo "==> [9/9] Setting up Timeshift and creating initial checkpoint..."
run_installer "install_timeshift.sh"

echo ""
echo "=================================================="
echo "==> All installations and configurations completed!"
echo "=================================================="

if [[ "$AUTO_LOGOUT" == true ]]; then
    echo ""
    echo "==> Logging out of the session in 5 seconds so Konsave theme changes take effect..."
    echo "    (Press Ctrl+C to cancel)"
    sleep 5

    if command -v qdbus6 >/dev/null 2>&1 && qdbus6 org.kde.Shutdown /Shutdown org.kde.Shutdown.logout >/dev/null 2>&1; then
        :
    elif command -v qdbus >/dev/null 2>&1 && qdbus org.kde.ksmserver /KSMServer logout 0 0 0 >/dev/null 2>&1; then
        :
    elif [[ -n "${XDG_SESSION_ID:-}" ]] && command -v loginctl >/dev/null 2>&1; then
        loginctl terminate-session "$XDG_SESSION_ID"
    else
        echo "Warning: Could not trigger automatic logout. Please log out and log back in manually." >&2
    fi
fi
