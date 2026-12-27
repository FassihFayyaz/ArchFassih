# ArchFassih

Interactive installer for a fresh Arch Linux `archinstall` minimal install using the **niri (waybar)** profile. It builds a niri + Noctalia desktop with optional CachyOS, Chaotic-AUR, applications, theming, and gaming support.

## Baseline

During `archinstall`, select:

- **niri (waybar)** profile and **Limine** bootloader
- NVIDIA drivers, `sddm`, `pipewire`, and `linux-zen`
- All fonts except `noto-cjk`

The profile already provides niri, Alacritty, Fuzzel, Mako, Waybar, Sway utilities, XWayland, and the GNOME desktop portal.

## What `install.sh` offers

Each section is optional and prompted interactively:

- Noctalia shell (removes packages it replaces)
- CachyOS repositories, kernel, and Limine hook
- Chaotic-AUR
- Essential apps: Kitty (replaces Alacritty), Luciole, Fastfetch, Zed, OpenCode, GitHub CLI, btop, Obsidian, EasyEffects, XWayland Satellite, Brave, Vesktop, and power-profiles-daemon
- AI apps (selectable): Antigravity, ChatGPT Desktop, Claude Code, Claude Desktop, and OpenAI Codex
- Audio tools: `pavucontrol`, `alsa-utils`, and `noise-suppression-for-voice`
- Cloudflare WARP (`cloudflare-warp-bin`)
- Flatpak with Stremio and Flatseal
- Utilities (including GNOME Disks `gnome-disk-utility`, `nano`, and `xdg-user-dirs`), shell tools, and JetBrains Mono Nerd Font
- GTK/Qt theming with nwg-look, Papirus, Adwaita, qt5ct, qt6ct, and Kvantum
- Gaming: Steam, Lutris, GOverlay, MangoHud, GameMode, and ProtonPlus

The script uses `sudo`, modifies package repositories, updates packages, and may remove packages when Noctalia is selected.

## Usage

```bash
git clone https://github.com/FassihFayyaz/ArchFassih.git
cd ArchFassih
chmod +x install.sh
./install.sh
```

## Dotfiles

Dotfiles are maintained separately in [FassihFayyaz/dotfiles](https://github.com/FassihFayyaz/dotfiles):

```bash
git clone https://github.com/FassihFayyaz/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow -t ~ */
```
