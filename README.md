# ArchFassih

Interactive installer for a fresh Arch Linux `archinstall` setup using **Umbriel** and **GRUB**. It builds an Umbriel + Noctalia desktop with optional CachyOS, Chaotic-AUR, applications, AI tools, theming, gaming, and swap setup.

## Baseline

During `archinstall`, select:

- **Umbriel** desktop (with Noctalia shell and `noctalia-greeter` / `greetd`) and **GRUB** bootloader
- `pipewire`, `networkmanager`, `bluez`, NVIDIA drivers, and `linux-zen`
- All fonts except `noto-cjk`

This baseline provides `umbriel`, `xdg-desktop-portal-umbriel`, `noctalia`, `noctalia-greeter` (`greetd`), `grub`, `efibootmgr`, XWayland, Alacritty, and Firefox.

## What `install.sh` offers

Each section is optional and prompted interactively:

- Umbriel + Noctalia shell and Noctalia greeter (`umbriel`, `xdg-desktop-portal-umbriel`, `noctalia`, `noctalia-greeter` with `greetd`, removing replaced packages if present)
- CachyOS repositories, kernel (`linux-cachyos`), optional `os-prober`, and GRUB config update
- Chaotic-AUR
- Essential apps: Kitty (replaces Alacritty), Luciole, Fastfetch, Zed, OpenCode, GitHub CLI, btop, Obsidian, EasyEffects, XWayland Satellite, Brave, Vesktop, and power-profiles-daemon
- AI apps (selectable): Antigravity, ChatGPT Desktop, Claude Code, Claude Desktop, and OpenAI Codex
- Audio tools: `pavucontrol`, `alsa-utils`, and `noise-suppression-for-voice`
- Cloudflare WARP (`cloudflare-warp-bin`)
- Flatpak with Stremio and Flatseal
- Utilities (including GNOME Disks `gnome-disk-utility`, `nano`, and `xdg-user-dirs`), shell tools, and JetBrains Mono Nerd Font
- GTK/Qt theming with nwg-look, Papirus, Adwaita, qt5ct, qt6ct, and Kvantum
- Gaming: Steam, Lutris, GOverlay, MangoHud, GameMode, and ProtonPlus
- AI-optimized swap file via `setup-swap.sh` (default 32 GB, auto-detects `ext4`/`btrfs`, plus VM sysctl tuning)

The script uses `sudo`, modifies package repositories, updates packages, may remove replaced packages (Noctalia defaults and Alacritty), and can configure a swap file and sysctl tuning.

## Usage

```bash
git clone https://github.com/FassihFayyaz/ArchFassih.git
cd ArchFassih
chmod +x install.sh setup-swap.sh
./install.sh
```

## AI-Optimized Swap File (`setup-swap.sh`)

Can be run at the end of `install.sh` or standalone:

```bash
./setup-swap.sh        # prompts for size (default: 32G)
./setup-swap.sh 32G    # pass size directly
```

- Auto-detects the root filesystem (`ext4`/`xfs` → `/swapfile`, `btrfs` → `/swap/swapfile` subvolume) and verifies at least 2 GiB free headroom.
- Enables swap immediately and adds it to `/etc/fstab` for persistence.
- Applies AI-friendly VM tuning in `/etc/sysctl.d/99-ai-swap.conf` (`vm.swappiness=10`, `vm.page-cluster=0`, `vm.vfs_cache_pressure=50`, `vm.watermark_boost_factor=0`, `vm.watermark_scale_factor=125`) designed to work alongside Arch's default `zswap`.

## Dotfiles

Dotfiles are maintained separately in [FassihFayyaz/dotfiles](https://github.com/FassihFayyaz/dotfiles):

```bash
git clone https://github.com/FassihFayyaz/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow -t ~ */
```
