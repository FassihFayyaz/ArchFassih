#!/bin/bash
#####################################
#    Created by Fassih Fayyaz       #
#####################################

set -euo pipefail

echo ":: AI-optimized swap file setup"

# Optional size argument (e.g. ./setup-swap.sh 32G), otherwise prompt with 32G default
if [[ $# -ge 1 ]]; then
    SWAP_SIZE="$1"
else
    read -p "Swap file size [default: 32G]: " -r input_size
    SWAP_SIZE="${input_size:-32G}"
fi

if [[ ! "$SWAP_SIZE" =~ ^[1-9][0-9]*[GgMm]$ ]]; then
    echo ":: Invalid swap size '$SWAP_SIZE' (expected format like 32G or 16384M)"
    exit 1
fi
SWAP_SIZE="${SWAP_SIZE^^}"

FSTYPE="$(findmnt -n -o FSTYPE /)"
if [[ "$FSTYPE" == "btrfs" ]]; then
    SWAPFILE="/swap/swapfile"
else
    SWAPFILE="/swapfile"
fi

echo ":: Detected root filesystem: $FSTYPE (target: $SWAPFILE, size: $SWAP_SIZE)"

if swapon --show=NAME --noheadings | grep -Fxq "$SWAPFILE"; then
    echo ":: $SWAPFILE is already active, skipping swap file creation"
elif [[ -e "$SWAPFILE" ]]; then
    echo ":: $SWAPFILE already exists but is not active."
    echo ":: Remove it manually or activate it with 'sudo swapon $SWAPFILE' before re-running."
    exit 1
else
    swap_bytes="$(numfmt --from=iec "$SWAP_SIZE")"
    avail_bytes="$(df -B1 --output=avail / | tail -n 1 | tr -d '[:space:]')"
    headroom_bytes=$((2 * 1024 * 1024 * 1024))

    if (( avail_bytes < swap_bytes + headroom_bytes )); then
        echo ":: Not enough free space on / for a $SWAP_SIZE swap file (need at least 2GiB headroom)."
        exit 1
    fi

    if [[ "$FSTYPE" == "btrfs" ]]; then
        if ! sudo btrfs subvolume show /swap &>/dev/null; then
            echo ":: Creating Btrfs subvolume /swap"
            sudo btrfs subvolume create /swap
        fi
        echo ":: Creating $SWAP_SIZE Btrfs swap file at $SWAPFILE"
        sudo btrfs filesystem mkswapfile --size "${SWAP_SIZE,,}" --uuid clear "$SWAPFILE"
    else
        echo ":: Creating $SWAP_SIZE swap file at $SWAPFILE"
        sudo mkswap -U clear --size "$SWAP_SIZE" --file "$SWAPFILE"
    fi

    echo ":: Enabling $SWAPFILE"
    sudo swapon "$SWAPFILE"
fi

echo ":: Ensuring $SWAPFILE is in /etc/fstab"
if ! grep -Eq "^[[:space:]]*${SWAPFILE}[[:space:]]" /etc/fstab; then
    printf '%s none swap defaults 0 0\n' "$SWAPFILE" | sudo tee -a /etc/fstab >/dev/null
else
    echo ":: $SWAPFILE already present in /etc/fstab, skipping"
fi

echo ":: Writing AI-optimized VM tuning to /etc/sysctl.d/99-ai-swap.conf"
sudo tee /etc/sysctl.d/99-ai-swap.conf >/dev/null <<'EOF'
# Keep active LLM tensors in RAM and avoid unnecessary SSD swap writes;
# zswap still compresses idle pages in RAM before spilling to the swap file
vm.swappiness = 10
vm.page-cluster = 0
vm.vfs_cache_pressure = 50
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
EOF

echo ":: Applying sysctl settings"
sudo sysctl --system >/dev/null

if swapon --show=NAME --noheadings | grep -q '/dev/zram'; then
    echo ":: Note: zram is also active; avoid running zram and zswap together."
fi

echo ":: Swap setup complete:"
swapon --show
free -h
sysctl vm.swappiness vm.page-cluster vm.vfs_cache_pressure vm.watermark_boost_factor vm.watermark_scale_factor
