#!/bin/bash
#####################################
#    Created by Fassih Fayyaz       #
#####################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

###############################################################################
#   Runs on top of: archinstall with Umbriel + Noctalia (or minimal).        #
#   archinstall baseline provides: umbriel, xdg-desktop-portal-umbriel,      #
#   noctalia, noctalia-greeter (greetd), grub, efibootmgr, pipewire,         #
#   networkmanager, bluez, linux-zen, and base fonts.                        #
###############################################################################

echo ":: ArchFassih setup for Umbriel"

###############################################################################
#                   Install Umbriel + Noctalia shell                          #
###############################################################################
read -p "Install Umbriel, Noctalia shell, and Noctalia greeter? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing umbriel, xdg-desktop-portal-umbriel, noctalia, and noctalia-greeter"
    sudo pacman -S --noconfirm --needed umbriel xdg-desktop-portal-umbriel noctalia noctalia-greeter

    echo ":: Enabling greetd (Noctalia greeter)"
    sudo systemctl enable greetd

    to_remove=()
    for pkg in waybar fuzzel network-manager-applet swaylock playerctl htop; do
        if pacman -Qi "$pkg" &>/dev/null; then
            to_remove+=("$pkg")
        fi
    done
    if [[ ${#to_remove[@]} -gt 0 ]]; then
        echo ":: Removing replaced packages: ${to_remove[*]}"
        sudo pacman -Rns --noconfirm "${to_remove[@]}"
    fi

    echo ":: Umbriel + Noctalia installed. (Umbriel & Noctalia configs come from dotfiles)"
fi

###############################################################################
#              Set up CachyOS repositories (mirrors + packages)              #
###############################################################################
read -p "Set up CachyOS repositories? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Downloading and running the CachyOS repo installer"
    cd /tmp
    curl -O https://mirror.cachyos.org/cachyos-repo.tar.xz
    tar xvf cachyos-repo.tar.xz
    cd cachyos-repo
    sudo ./cachyos-repo.sh

    echo ":: Syncing mirrors and updating all packages"
    sudo pacman -Syyu --noconfirm
fi

###############################################################################
#                  Install CachyOS kernel + update GRUB                       #
###############################################################################
read -p "Install CachyOS kernel (linux-cachyos) and update GRUB? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing linux-cachyos kernel and headers"
    sudo pacman -S --noconfirm --needed linux-cachyos linux-cachyos-headers

    read -p "Enable os-prober for GRUB (detect other OSes like Windows)? (y/n) " -r
    if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
        echo ":: Installing os-prober"
        sudo pacman -S --noconfirm --needed os-prober
        if grep -Eq '^#?GRUB_DISABLE_OS_PROBER=' /etc/default/grub; then
            sudo sed -Ei 's/^#?GRUB_DISABLE_OS_PROBER=.*/GRUB_DISABLE_OS_PROBER=false/' /etc/default/grub
        else
            echo 'GRUB_DISABLE_OS_PROBER=false' | sudo tee -a /etc/default/grub >/dev/null
        fi
    fi

    echo ":: Regenerating GRUB configuration"
    sudo grub-mkconfig -o /boot/grub/grub.cfg
fi

###############################################################################
#                         Set up Chaotic-AUR repository                      #
###############################################################################
read -p "Set up Chaotic-AUR repository? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Importing and trusting the Chaotic-AUR signing key"
    sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
    sudo pacman-key --lsign-key 3056513887B78AEB

    echo ":: Installing chaotic-keyring and chaotic-mirrorlist"
    sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
    sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'

    echo ":: Appending [chaotic-aur] to /etc/pacman.conf"
    if ! grep -q '\[chaotic-aur\]' /etc/pacman.conf; then
        printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a /etc/pacman.conf
    else
        echo ":: [chaotic-aur] already present, skipping"
    fi
fi

###############################################################################
#                     Install essential applications                          #
###############################################################################
read -p "Install essential applications? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing essential apps"
    sudo pacman -S --noconfirm kitty luciole fastfetch zed opencode github-cli btop power-profiles-daemon obsidian easyeffects xwayland-satellite
    if pacman -Qi alacritty &>/dev/null; then
        echo ":: Removing alacritty (replaced by kitty)"
        sudo pacman -Rns --noconfirm alacritty
    fi
    echo ":: Enabling power-profiles-daemon"
    sudo systemctl enable --now power-profiles-daemon
    echo ":: Installing brave-origin-bin and vesktop-bin"
    sudo pacman -S --noconfirm brave-origin-bin vesktop-bin
fi

###############################################################################
#                           Install AI applications                           #
###############################################################################
read -p "Install AI apps? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo "Select AI apps to install:"
    echo "  1) antigravity      - Google Antigravity"
    echo "  2) chatgpt-desktop  - ChatGPT Desktop"
    echo "  3) claude-code      - Claude Code CLI"
    echo "  4) claude-desktop   - Claude Desktop"
    echo "  5) openai-codex     - OpenAI Codex CLI"
    read -p "Enter numbers separated by spaces (e.g. 1 3), or 'all' to install all: " -r ai_choices

    ai_pkgs=()
    declare -A ai_seen=()
    read -ra ai_choice_arr <<< "${ai_choices//,/ }" || true

    if [[ ${#ai_choice_arr[@]} -gt 0 ]]; then
        for choice in "${ai_choice_arr[@]}"; do
            pkg=""
            case "${choice,,}" in
                all|a)
                    ai_pkgs=(antigravity chatgpt-desktop claude-code claude-desktop openai-codex)
                    break
                    ;;
                1) pkg="antigravity" ;;
                2) pkg="chatgpt-desktop" ;;
                3) pkg="claude-code" ;;
                4) pkg="claude-desktop" ;;
                5) pkg="openai-codex" ;;
                *) echo ":: Unknown option '$choice', skipping" ;;
            esac
            if [[ -n "$pkg" && -z "${ai_seen[$pkg]+x}" ]]; then
                ai_seen["$pkg"]=1
                ai_pkgs+=("$pkg")
            fi
        done
    fi

    if [[ ${#ai_pkgs[@]} -gt 0 ]]; then
        echo ":: Installing AI apps: ${ai_pkgs[*]}"
        sudo pacman -S --noconfirm "${ai_pkgs[@]}"
    else
        echo ":: No AI apps selected, skipping"
    fi
fi

###############################################################################
#                              Install audio tools                            #
###############################################################################
read -p "Install audio tools (pavucontrol, alsa-utils, noise-suppression-for-voice)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing audio tools"
    sudo pacman -S --noconfirm pavucontrol alsa-utils noise-suppression-for-voice
fi

###############################################################################
#                           Install Cloudflare WARP                           #
###############################################################################
read -p "Install Cloudflare WARP (cloudflare-warp-bin)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing cloudflare-warp-bin"
    sudo pacman -S --noconfirm cloudflare-warp-bin
    echo ":: Enabling warp-svc"
    sudo systemctl enable --now warp-svc
fi

###############################################################################
#                         Install flatpak and flatpak apps                    #
###############################################################################
read -p "Install flatpak + Stremio/Flatseal? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing flatpak"
    sudo pacman -S --noconfirm flatpak
    echo ":: Adding flathub remote"
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    echo ":: Installing Stremio and Flatseal"
    flatpak install --noninteractive flathub com.stremio.Stremio com.github.tchx84.Flatseal
fi

###############################################################################
#                         Install utilities (archives, etc.)                  #
###############################################################################
read -p "Install utilities (ntfs-3g, archive tools, stow, gnome-disk-utility, nano, xdg-user-dirs)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing utilities"
    sudo pacman -S --noconfirm ntfs-3g xarchiver unrar unzip stow gnome-disk-utility nano xdg-user-dirs
    echo ":: Updating XDG user directories"
    xdg-user-dirs-update
fi

###############################################################################
#                              Install shell tools                            #
###############################################################################
read -p "Install shell tools (starship, fzf, zoxide, eza)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing shell tools"
    sudo pacman -S --noconfirm starship fzf zoxide eza
fi

###############################################################################
#                               Install fonts                                 #
###############################################################################
read -p "Install fonts (jetbrains-mono-nerd)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing fonts"
    sudo pacman -S --noconfirm ttf-jetbrains-mono-nerd
fi

###############################################################################
#                            GTK Theming (nwg-look)                           #
###############################################################################
read -p "Set up GTK theming (nwg-look, papirus, adw-gtk-theme)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing GTK theming packages"
    sudo pacman -S --noconfirm nwg-look papirus-icon-theme adw-gtk-theme
    echo ":: Open nwg-look and set: adwaita-dark theme, JetBrains Mono Nerd Font as default,"
    echo ":: adwaita cursor, and Papirus-Dark icons."
    read -p "Launch nwg-look now? (y/n) " -r
    if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
        nwg-look
    fi
fi

###############################################################################
#                            QT Theming (qt5ct/qt6ct)                         #
###############################################################################
read -p "Set up QT theming (qt5ct, qt6ct, kvantum)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Installing QT theming packages"
    sudo pacman -S --noconfirm qt5ct qt6ct kvantum

    echo ":: Setting QT_QPA_PLATFORMTHEME=qt6ct in ~/.bashrc"
    if ! grep -q 'QT_QPA_PLATFORMTHEME=qt6ct' "$HOME/.bashrc" 2>/dev/null; then
        printf '\nexport QT_QPA_PLATFORMTHEME=qt6ct\n' >> "$HOME/.bashrc"
    fi

    echo ":: Open qt6ct/qt5ct and set: Kvantum dark theme, JetBrains Mono font, Papirus-Dark icons."
    read -p "Launch qt6ct now? (y/n) " -r
    if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
        qt6ct
    fi
    read -p "Launch qt5ct now? (y/n) " -r
    if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
        qt5ct
    fi
fi

###############################################################################
#                              Setup Gaming                                   #
###############################################################################
read -p "Setup gaming (steam, lutris, goverlay, mangohud, gamemode, protonplus)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    echo ":: Enabling multilib repo (required for steam)"
    if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
        sudo sed -i '/^#\[multilib\]/{s/^#//;n;s/^#//}' /etc/pacman.conf
        sudo pacman -Syy
    fi

    echo ":: Installing lib32-nvidia-utils first to avoid the vulkan provider prompt"
    sudo pacman -S --noconfirm lib32-nvidia-utils

    echo ":: Installing gaming packages"
    sudo pacman -S --noconfirm steam lutris goverlay mangohud gamemode protonplus
fi

###############################################################################
#                        Setup AI-Optimized Swap File                         #
###############################################################################
read -p "Setup AI-optimized swap file (default 32GB)? (y/n) " -r
if [[ $REPLY == "y" || $REPLY == "Y" ]]; then
    bash "$SCRIPT_DIR/setup-swap.sh"
fi

echo ":: Done. More sections coming soon."
