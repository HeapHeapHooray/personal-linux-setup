#!/usr/bin/env bash
#
# install_everything.sh
# Complete setup script for personal Linux environment.
# Repository: https://github.com/HeapHeapHooray/personal-linux-setup
#

set -euo pipefail

AUTO_LOGOUT=true
for arg in "$@"; do
    case "$arg" in
        --no-logout)
            AUTO_LOGOUT=false
            ;;
        *)
            echo "Unknown option: $arg" >&2
            echo "Usage: $(basename "${0:-install_everything.sh}") [--no-logout]" >&2
            exit 1
            ;;
    esac
done

# Determine repository base and local script directory if executed from a cloned repository
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd || echo "")"
REMOTE_REPO_BASE="https://raw.githubusercontent.com/HeapHeapHooray/personal-linux-setup/refs/heads/main"

run_installer() {
    local script_name="$1"
    local local_script="${SCRIPT_DIR:+$SCRIPT_DIR/$script_name}"
    local remote_url="$REMOTE_REPO_BASE/$script_name"

    echo ""
    echo "=================================================="
    echo "==> Running $script_name..."
    echo "=================================================="

    if [[ -n "${local_script:-}" && -f "$local_script" ]]; then
        echo "--> Found local script, executing $local_script..."
        bash "$local_script"
    else
        echo "--> Downloading and executing from remote repository..."
        curl -sSL "$remote_url" | bash -s
    fi
}

echo "=================================================="
echo "==> Starting Personal Linux Setup"
echo "=================================================="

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
