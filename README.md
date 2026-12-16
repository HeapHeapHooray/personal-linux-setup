# personal-linux-setup

Personal setup scripts to replicate my Linux workstation environment quickly when setting up a new machine or reinstalling.

> [!IMPORTANT]
> **Compatibility:** This project is **only guaranteed to work on KDE neon**. Many scripts assume APT/Ubuntu packaging, KDE Plasma (e.g. Konsave / ShadowCandii rice), or KDE neon-specific repos and patches.

## Quick Start

### Run everything directly (remote)

```bash
curl -fsSL https://raw.githubusercontent.com/HeapHeapHooray/personal-linux-setup/refs/heads/main/install_everything.sh | bash
```

### Or clone and run locally

```bash
git clone https://github.com/HeapHeapHooray/personal-linux-setup.git
cd personal-linux-setup
./install_everything.sh
```

`install_everything.sh` automatically uses local scripts when run from a cloned repository, or fetches them from GitHub when piped directly to `bash`. Failing installer scripts are automatically retried up to `3` times (5 seconds apart) before aborting; customize with `-r, --retries <N>` / `--retry-delay <SECS>` (or `MAX_RETRIES` / `RETRY_DELAY` environment variables).

## What `install_everything.sh` Does

1. **Core prerequisites (APT):** `curl`, `wget`, `tar`, `unzip`, `git`
2. **Applications:** runs the enabled modular installers listed below
3. **CLI utilities (APT):** `neofetch`, `ncdu`, `htop`, `btop`, `trash-cli`
4. **Shell tweaks (`~/.bashrc`):** sets `alias rm=trash-put` and ensures `~/.local/bin` is on `PATH`
5. **Python tooling:** installs [Astral `uv`](https://docs.astral.sh/uv/) along with `konsave` and `mozapp`
6. **Minecraft setup:** runs `setup_minecraft.sh`
7. **Desktop customization:** applies the ShadowCandii KDE Plasma profile, installs wallpapers, and deploys personal dotfiles
8. **System backups:** installs and configures Timeshift headlessly (Daily 5 + Weekly 3) and creates the initial checkpoint

## Included Scripts

Every script can also be executed standalone (e.g., `./install_steam.sh`).

### Included in `install_everything.sh`

| Script | Description |
| --- | --- |
| `install_google_chrome.sh` | Installs Google Chrome Stable from Google's APT repository and sets it as the default browser. |
| `install_quickemu.sh` (disabled for now) | Installs [Quickemu](https://github.com/quickemu-project/quickemu) from the official PPA. |
| `install_portablemc.sh` | Downloads and installs the latest Linux release of [PortableMC](https://github.com/theorzr/portablemc) into `~/.local/bin`. |
| `install_minecraft_mod_manager.sh` | Downloads and installs the latest Linux release of [Minecraft Mod Manager (`mmm`)](https://github.com/meza/minecraft-mod-manager) into `~/.minecraft`. |
| `install_mimo.sh` | Installs [mimo](https://github.com/HeapHeapHooray/mimo). |
| `install_agy.sh` | Installs the [Google Antigravity CLI (`agy`)](https://antigravity.google/docs/getting-started) via the official installer. |
| `install_krita.sh` | Installs [Krita](https://krita.org/) via APT. |
| `install_steam.sh` | Enables `i386` multiarch, installs Valve's official `.deb` (`steam-launcher`), and installs `steam-libs-amd64` / `steam-libs-i386`. |
| `install_qbittorrent.sh` | Installs [qBittorrent](https://www.qbittorrent.org/) from the official stable PPA (`ppa:qbittorrent-team/qbittorrent-stable`). |
| `install_mpv.sh` | Installs [MPV](https://mpv.io/) via APT and sets it as the default player for common video formats. |
| `install_playstream.sh` | Installs [playstream](https://github.com/HeapHeapHooray/playstream). |
| `install_eternal_summer.sh` | Downloads and runs [eternal_summer](https://github.com/HeapHeapHooray/eternal_summer). |
| `setup_minecraft.sh` | Configures Minecraft via [PersonalMinecraftSetup](https://github.com/HeapHeapHooray/PersonalMinecraftSetup). |
| `install_shadowcandii.sh` | Imports and applies the [ShadowCandii](https://github.com/HeapHeapHooray/ShadowCandii) KDE Plasma rice via Konsave. |
| `install_wallpapers.sh` | Installs [DailyDriverWallpapers](https://github.com/HeapHeapHooray/DailyDriverWallpapers). |
| `setup_dotfiles.sh` | Fetches and installs personal dotfiles (`--no-backup`) from [personal-dotfiles](https://github.com/HeapHeapHooray/personal-dotfiles). |
| `install_timeshift.sh` | Installs Timeshift via APT, configures it headlessly (auto-detecting BTRFS vs RSYNC, Daily keep 5 + Weekly keep 3, cron job enabled), and creates the initial checkpoint. |

### Optional / Hardware-Specific Scripts

| Script | Description |
| --- | --- |
| `install_rocm.sh` | Downloads and installs the latest `amdgpu-install` `.deb` from AMD's repo, patches it for KDE neon, installs ROCm/HIP targeting AMD RX 7600 (`gfx1102`), and configures `/etc/profile.d/rocm.sh`. Run manually with `sudo ./install_rocm.sh`. |

## Post-Install

When `install_everything.sh` finishes, it automatically logs out of the KDE Plasma session after a 5-second countdown so all KDE Plasma theme/layout changes (`ShadowCandii` via Konsave) and `~/.bashrc` updates take effect when you log back in. Pass `--no-logout` to skip the automatic logout.
