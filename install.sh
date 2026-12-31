#!/bin/bash
# Installs these dotfiles on Arch Linux: packages, repo, Oh My Zsh and symlinks.
# Asks before anything optional. Safe to run again.
#
# On a new machine:
#   bash <(curl -fsSL https://raw.githubusercontent.com/mkavanagh-23/hypr-framework/main/install.sh)

set -euo pipefail

REPO="mkavanagh-23/hypr-framework"
# .zshrc and stow_all.sh expect this location
DOTFILES_DIR="$HOME/.dotfiles"
STOW_DIR="$DOTFILES_DIR/dotfiles"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

PACKAGES=(
    # Install tools
    git stow base-devel

    # Desktop
    hyprland hyprlock hypridle hyprpaper hyprshutdown hyprpolkitagent
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk quickshell rofi mako ghostty
    pipewire pipewire-pulse pipewire-alsa wireplumber pavucontrol playerctl brightnessctl
    networkmanager tailscale bluez blueman upower fprintd sway-contrib wl-clipboard cliphist libnotify
    xdg-utils psmisc jq pacman-contrib flatpak kvantum qt6ct papirus-icon-theme
    otf-geist-mono-nerd ttf-noto-nerd noto-fonts noto-fonts-emoji

    # Shell and command line tools
    zsh starship zoxide eza duf fzf bat btop fastfetch yazi github-cli

    # Neovim
    neovim ripgrep tree-sitter-cli nodejs npm go python unzip
)
AUR_PACKAGES=(carapace-bin zen-browser-bin nordvpn-bin papirus-folders)

OPTIONAL_PACKAGES=(thunar gvfs discord tmux screen yt-dlp chafa sassc hyprpwcenter mpv bubblewrap vim)
OPTIONAL_AUR_PACKAGES=(tmux-sessionizer betterbird-bin betterdiscord-installer-bin bdcli-bin qimgv localsend collabora-office-bin powershell-bin)

SERVICES=(NetworkManager bluetooth nordvpnd tailscaled)

warnings=()

heading() { printf '\n\e[1;34m:: %s\e[0m\n' "$1"; }
success() { printf '\e[32m%s\e[0m\n' "$1"; }
die() { printf '\e[31mError: %s\e[0m\n' "$1" >&2; exit 1; }

# Problems that don't stop the install are repeated at the end
warn() {
    printf '\e[33mWarning: %s\e[0m\n' "$1" >&2
    warnings+=("$1")
}

# ask <question> <default: y|n>
ask() {
    local reply hint="[y/N]"
    [[ $2 == y ]] && hint="[Y/n]"
    read -rp "$1 $hint " reply || die "No answer given"
    [[ ${reply:-$2} == [Yy]* ]]
}

check_system() {
    ((EUID != 0)) || die "Run this as your normal user, not as root"
    command -v pacman >/dev/null || die "This script needs Arch Linux (pacman was not found)"
    command -v sudo >/dev/null || die "sudo is not installed"
    [[ -t 0 ]] || die "This script asks questions, so run it in a terminal and not through a pipe"
    sudo -v || die "sudo access is needed to install packages"
}

install_packages() {
    heading "Installing packages"
    # Upgrades the system too, as Arch doesn't support partial upgrades
    sudo pacman -Syu --needed "${PACKAGES[@]}"
}

install_paru() {
    command -v paru >/dev/null && return

    heading "Building paru"
    local build_dir status=0
    build_dir=$(mktemp -d)
    git clone https://aur.archlinux.org/paru.git "$build_dir/paru" &&
        (cd "$build_dir/paru" && makepkg -si) || status=$?
    rm -rf "$build_dir"
    return "$status"
}

install_aur_packages() {
    if ! install_paru; then
        warn "paru could not be built, so these were not installed: ${AUR_PACKAGES[*]}"
        return
    fi

    heading "Installing AUR packages"
    paru -S --needed "${AUR_PACKAGES[@]}" ||
        warn "AUR packages were not all installed. Retry with: paru -S --needed ${AUR_PACKAGES[*]}"
}

install_optional_packages() {
    heading "Optional packages"
    echo "${OPTIONAL_PACKAGES[*]} ${OPTIONAL_AUR_PACKAGES[*]}"
    ask "Install these too?" n || return 0

    sudo pacman -S --needed "${OPTIONAL_PACKAGES[@]}" ||
        warn "Optional packages were not all installed"
    if command -v paru >/dev/null; then
        paru -S --needed "${OPTIONAL_AUR_PACKAGES[@]}" ||
            warn "Optional AUR packages were not all installed"
    fi
}

clone_repo() {
    heading "Getting the dotfiles"
    if [[ -e $DOTFILES_DIR ]]; then
        local origin
        origin=$(git -C "$DOTFILES_DIR" remote get-url origin 2>/dev/null) || origin=""
        [[ $origin == *"$REPO"* ]] ||
            die "$DOTFILES_DIR already exists and is not a clone of $REPO. Move it away and run this again"
        echo "Using the existing clone in $DOTFILES_DIR (not pulling changes)"
    else
        # HTTPS needs no SSH key, which a new machine won't have yet. Pushing uses SSH
        git clone "https://github.com/$REPO.git" "$DOTFILES_DIR"
        git -C "$DOTFILES_DIR" remote set-url --push origin "git@github.com:$REPO.git"
    fi
    git -C "$DOTFILES_DIR" submodule update --init --recursive
}

# Has to happen before stowing, as the zsh plugins are linked into its directory
install_oh_my_zsh() {
    [[ -f $HOME/.oh-my-zsh/oh-my-zsh.sh ]] && return

    heading "Installing Oh My Zsh"
    # Cloned because its installer would create its own .zshrc
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
}

# Prints the paths, relative to $HOME, that would stop stow from linking
find_conflicts() {
    local repo pkg file part path target
    local -a parts
    repo=$(realpath "$DOTFILES_DIR")

    for pkg in "$STOW_DIR"/*/; do
        while IFS= read -r -d '' file; do
            path=""
            IFS=/ read -ra parts <<<"$file"
            for part in "${parts[@]}"; do
                path="${path:+$path/}$part"
                target="$HOME/$path"

                if [[ -L $target ]]; then
                    # Relative links into the repo are stow's own
                    if [[ $(readlink "$target") == /* || $(realpath -m "$target") != "$repo"/* ]]; then
                        printf '%s\n' "$path"
                    fi
                    break
                elif [[ ! -e $target ]]; then
                    break
                elif [[ -d $target && -d $pkg$path && ! -L $pkg$path ]]; then
                    continue
                else
                    printf '%s\n' "$path"
                    break
                fi
            done
        # Stow ignores .git and .gitignore
        done < <(find "$pkg" \( -type f -o -type l \) ! -name .git ! -name .gitignore -printf '%P\0')
    done | sort -u
}

link_dotfiles() {
    heading "Linking config files"

    # Where these exist, stow links only the files inside them. Otherwise it links
    # the whole directory, and apps would write their own files into the repo
    mkdir -p "$HOME"/.config/{cider,BetterDiscord/themes,ArtCraft/themes/library} "$HOME"/.scripts "$HOME"/Pictures/Screenshots \
        "$HOME"/.local/share/{themes,icons,color-schemes,applications}

    local -a conflicts packages
    local path
    mapfile -t conflicts < <(find_conflicts)
    if ((${#conflicts[@]})); then
        echo "These already exist in $HOME and are in the way:"
        printf '  %s\n' "${conflicts[@]}"
        ask "Move them to $BACKUP_DIR?" y || die "Nothing was linked. Move the files away and run this again"

        for path in "${conflicts[@]}"; do
            mkdir -p "$BACKUP_DIR/$(dirname "$path")"
            mv -T "$HOME/$path" "$BACKUP_DIR/$path"
        done
        success "Moved to $BACKUP_DIR"
    fi

    packages=("$STOW_DIR"/*/)
    packages=("${packages[@]%/}")
    # Stow checks every package first, and changes nothing if there is a conflict
    stow --dir="$STOW_DIR" --target="$HOME" --stow "${packages[@]##*/}" ||
        die "Stow failed, see the messages above"
    success "Linked: ${packages[*]##*/}"
}

# Creates the links and files that depend on the theme, which aren't in the repo
set_up_theme() {
    heading "Selecting the theme"

    local switch="$HOME/.scripts/theme-switch.sh" mode
    # Dark, unless light mode was selected before
    mode=$("$switch" status) && "$switch" "$mode" ||
        warn "Could not select the theme. Retry with: $switch dark"
    # Bat only finds the themes in its config folder after this
    bat cache --build >/dev/null || warn "Could not load bat's themes. Retry with: bat cache --build"
}

set_up_system() {
    heading "System setup"

    if ask "Enable services (${SERVICES[*]})?" y; then
        local service
        for service in "${SERVICES[@]}"; do
            # Started at the next boot, so the current network connection isn't interrupted
            sudo systemctl enable "$service" || warn "Could not enable $service"
        done
    fi

    if getent group nordvpn >/dev/null && ! id -nG "$(id -un)" | grep -qw nordvpn; then
        if ask "Add $(id -un) to the nordvpn group, to control NordVPN without root?" y; then
            sudo usermod -aG nordvpn "$(id -un)" || warn "Could not add you to the nordvpn group"
        fi
    fi

    if [[ $(getent passwd "$(id -un)" | cut -d: -f7) != */zsh ]]; then
        # Hyprland is started from .zprofile
        if ask "Make zsh your login shell? Hyprland only starts at login with zsh" y; then
            chsh -s /usr/bin/zsh || warn "Could not change the shell. Retry with: chsh -s /usr/bin/zsh"
        fi
    fi

    if command -v papirus-folders >/dev/null; then
        local theme
        for theme in Papirus Papirus-Dark Papirus-Light; do
            sudo papirus-folders -C paleorange -t "$theme" || warn "Could not color the folders of $theme"
        done
    fi
}

finish() {
    heading "Finished"
    if ((${#warnings[@]})); then
        echo "Some steps need attention:"
        printf '  - %s\n' "${warnings[@]}"
        echo
    fi

    cat <<EOF
Still to do by hand:
  - Check the machine-specific settings listed in $DOTFILES_DIR/README.md
    (monitors, wallpapers, backlight)
  - Reboot, then log in on tty1 to start Hyprland
  - fprintd-enroll                       Fingerprint unlock
  - nordvpn login                        VPN widget and menus
  - sudo tailscale up --operator=\$USER   Tailscale widget
  - gh auth login                        New Git Project menu
  - nvim                                 Installs its plugins on first launch

Open each of these once, close it, then run its script to theme it:
  - Zen          $DOTFILES_DIR/zen/setup.sh
  - Betterbird   $DOTFILES_DIR/betterbird/setup.sh
  - Cider        ~/.scripts/cider-apply-css.sh

Discord is themed through BetterDiscord, see "Discord" in the README.

Right-click the time in the bar to switch between dark and light mode.
EOF
}

main() {
    check_system
    install_packages
    install_aur_packages
    install_optional_packages
    clone_repo
    install_oh_my_zsh
    link_dotfiles
    set_up_theme
    set_up_system
    finish
}

# Called last, so nothing runs if the download was cut off
main "$@"
