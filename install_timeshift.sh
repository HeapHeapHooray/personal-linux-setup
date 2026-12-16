#!/usr/bin/env bash
#
# install_timeshift.sh
# Install Timeshift, configure it headlessly (without opening the GUI) with a
# Daily (keep 5) + Weekly (keep 3) schedule, and create the initial checkpoint.
#

set -euo pipefail

TARGET_DEVICE=""
SNAPSHOT_COMMENT="Initial system setup"
SKIP_SNAPSHOT=false

print_usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install Timeshift, configure it headlessly, and create the first checkpoint.

Options:
  -d, --device <DEV>     Snapshot target partition (default: root filesystem device)
  -c, --comment <TEXT>   Comment for the initial snapshot (default: "Initial system setup")
      --skip-snapshot    Install and configure Timeshift without creating the initial snapshot
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -d|--device)
            if [[ -z "${2:-}" ]]; then
                echo "Error: --device requires a block device path (e.g. /dev/nvme0n1p1)." >&2
                exit 1
            fi
            TARGET_DEVICE="$2"
            shift 2
            ;;
        -c|--comment)
            if [[ -z "${2:-}" ]]; then
                echo "Error: --comment requires a description string." >&2
                exit 1
            fi
            SNAPSHOT_COMMENT="$2"
            shift 2
            ;;
        --skip-snapshot)
            SKIP_SNAPSHOT=true
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Error: Unknown option '$1'" >&2
            print_usage >&2
            exit 1
            ;;
    esac
done

echo "==> Installing Timeshift..."
sudo apt update
sudo apt install -y timeshift

# Resolve root device and filesystem info
ROOT_SOURCE="$(findmnt -no SOURCE /)"
ROOT_DEVICE="${ROOT_SOURCE%%\[*}"
ROOT_FSTYPE="$(findmnt -no FSTYPE /)"
ROOT_OPTIONS="$(findmnt -no OPTIONS /)"

if [[ -z "$TARGET_DEVICE" ]]; then
    TARGET_DEVICE="$ROOT_DEVICE"
fi

TARGET_UUID="$(sudo blkid -s UUID -o value "$TARGET_DEVICE" 2>/dev/null || findmnt -no UUID "$TARGET_DEVICE" 2>/dev/null || true)"
if [[ -z "$TARGET_UUID" ]]; then
    echo "Error: Could not determine UUID for target device '$TARGET_DEVICE'." >&2
    exit 1
fi

# Auto-detect BTRFS mode (requires btrfs root with standard @ subvolume on the target device)
BTRFS_MODE="false"
if [[ "$ROOT_FSTYPE" == "btrfs" && "$TARGET_DEVICE" == "$ROOT_DEVICE" ]] \
    && command -v btrfs >/dev/null 2>&1 \
    && [[ ",$ROOT_OPTIONS," == *",subvol=/@,"* || ",$ROOT_OPTIONS," == *",subvol=@,"* ]]; then
    BTRFS_MODE="true"
fi

MODE_LABEL="RSYNC"
[[ "$BTRFS_MODE" == "true" ]] && MODE_LABEL="BTRFS"

echo "==> Configuring Timeshift headlessly..."
echo "--> Target device: $TARGET_DEVICE (UUID: $TARGET_UUID)"
echo "--> Snapshot mode: $MODE_LABEL"
echo "--> Schedule:      Daily (keep 5), Weekly (keep 3)"

sudo mkdir -p /etc/timeshift
if [[ -f /etc/timeshift/timeshift.json ]]; then
    sudo cp /etc/timeshift/timeshift.json /etc/timeshift/timeshift.json.bak
    echo "--> Backed up existing config to /etc/timeshift/timeshift.json.bak"
fi

sudo tee /etc/timeshift/timeshift.json >/dev/null <<EOF
{
  "backup_device_uuid" : "$TARGET_UUID",
  "parent_device_uuid" : "",
  "do_first_run" : "false",
  "btrfs_mode" : "$BTRFS_MODE",
  "include_btrfs_home_for_backup" : "false",
  "include_btrfs_home_for_restore" : "false",
  "stop_cron_emails" : "true",
  "schedule_monthly" : "false",
  "schedule_weekly" : "true",
  "schedule_daily" : "true",
  "schedule_hourly" : "false",
  "schedule_boot" : "false",
  "count_monthly" : "2",
  "count_weekly" : "3",
  "count_daily" : "5",
  "count_hourly" : "6",
  "count_boot" : "5",
  "date_format" : "%Y-%m-%d %H:%M:%S",
  "exclude" : [],
  "exclude-apps" : []
}
EOF

echo "==> Enabling Timeshift cron schedule..."
sudo tee /etc/cron.d/timeshift-hourly >/dev/null <<'EOF'
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
MAILTO=""

0 * * * * root timeshift --check --scripted
EOF
sudo chmod 644 /etc/cron.d/timeshift-hourly
sudo systemctl enable --now cron 2>/dev/null || true

if [[ "$SKIP_SNAPSHOT" == false ]]; then
    echo "==> Creating initial Timeshift checkpoint ('$SNAPSHOT_COMMENT')..."
    sudo timeshift --create --comments "$SNAPSHOT_COMMENT" --tags O --yes --scripted
    echo "==> Current snapshots:"
    sudo timeshift --list
else
    echo "==> Skipping initial snapshot creation (--skip-snapshot specified)."
fi

echo "==> Timeshift setup complete!"
