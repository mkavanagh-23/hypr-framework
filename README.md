# Hyprland .dotfiles

Themed with colors based on [OldWorld](https://github.com/dgox16/oldworld.nvim).

Powered by: [Hyprland](https://github.com/hyprwm/Hyprland), [Quickshell](https://quickshell.org/), [Hyprlock](https://github.com/hyprwm/hyprlock), [rofi](https://github.com/davatorium/rofi), [mako](https://github.com/emersion/mako), and [Ghostty](https://ghostty.org/).

<div align="center">
    <img src="https://github.com/mkavanagh-23/dotfiles/blob/e3ce95ec50e0e9bf6d60c2fecade10522f35c2ae/screenshots/fetch_menu.png" width="640" height="360"/>
    <img src="https://github.com/mkavanagh-23/dotfiles/blob/e3ce95ec50e0e9bf6d60c2fecade10522f35c2ae/screenshots/nvim_split.png" width="640" height="360"/>
</div>

This directory contains the dotfiles for my system. 
Designed for use on Arch Linux on a Framework Laptop 13 Pro (Intel). See [Machine-specific settings](#machine-specific-settings) before using them on other hardware.

## Quick install

On a working Arch install, as a user with sudo access:

```
bash <(curl -fsSL https://raw.githubusercontent.com/mkavanagh-23/hypr-framework/main/install.sh)
```

This runs 'install.sh', which does the steps under [Dependencies](#dependencies) and [Installation](#installation). It asks before installing optional packages, moving existing config files to '~/.dotfiles-backup' and changing system settings. Afterwards, continue with [First-time setup](#first-time-setup) and [Machine-specific settings](#machine-specific-settings).

> **Note:** This script was created with [Claude Code](https://claude.com/claude-code) and is not production-tested. Use it at your own risk.

## Dependencies

These commands assume a working Arch install with an internet connection and a user with sudo access.

### Git and Stow

These files use [GNU Stow](https://www.gnu.org/software/stow/) to manage dotfiles in the user's home directory. Dotfiles are stored in '~/.dotfiles/dotfiles' with each package's files stored in a respective directory. Dotfiles are then symlinked into the user's home directory with the 'stow --target=$HOME' command.

```
sudo pacman -S --needed git stow base-devel
```

### Desktop

The Hyprland config is written in Lua, so it needs a Hyprland version with Lua config support (currently used with 0.57).

```
sudo pacman -S --needed hyprland hyprlock hypridle hyprpaper hyprshutdown hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk quickshell rofi mako ghostty \
  pipewire pipewire-pulse pipewire-alsa wireplumber pavucontrol playerctl brightnessctl \
  networkmanager tailscale bluez blueman upower fprintd sway-contrib wl-clipboard libnotify \
  xdg-utils psmisc jq pacman-contrib flatpak kvantum qt6ct \
  otf-geist-mono-nerd ttf-noto-nerd noto-fonts noto-fonts-emoji
```

'sway-contrib' provides grimshot for screenshots, and 'pacman-contrib' provides checkupdates for the updates widget.

### Shell and command line tools

```
sudo pacman -S --needed zsh starship zoxide eza duf fzf bat btop fastfetch yazi github-cli
```

### Neovim

Plugins, language servers and Treesitter parsers are installed on first launch, which needs a compiler and these tools:

```
sudo pacman -S --needed neovim ripgrep tree-sitter-cli nodejs npm go python unzip
```

### AUR packages

The updates widget and script use [paru](https://github.com/Morganamilo/paru), which has to be built first:

```
git clone https://aur.archlinux.org/paru.git /tmp/paru
cd /tmp/paru && makepkg -si
```

```
paru -S carapace-bin zen-browser-bin nordvpn-bin
```

'.zshrc' loads carapace in every shell. NordVPN is used by the VPN widget and menus.

### Optional

| Package | Used for |
| --- | --- |
| thunar, thunderbird, discord | Apps opened by keybinds |
| tmux, tmux-sessionizer (AUR) | Opening the new project at the end of 'gh-new-repo.sh' |
| screen | 'serialmonitor.sh' |
| yt-dlp | 'video-download.sh' |
| [Cider](https://cider.sh/) | Music player, themed with 'cider-apply-css.sh' |
| [Claude Code](https://claude.com/claude-code) | Neovim's claudecode plugin |
| sassc | Rebuilding the GTK4 theme |
| kitty | Alternative terminal, config included |

## Installation

First, check out the dotfiles repo in your $HOME directory using git:

```
git clone --recurse-submodules git@github.com:mkavanagh-23/hypr-framework.git ~/.dotfiles
cd ~/.dotfiles
```

This needs an SSH key added to GitHub. Without one, clone 'https://github.com/mkavanagh-23/hypr-framework.git' instead.

The zsh plugins, GTK theme and icons are git submodules. If you cloned without `--recurse-submodules`, fetch them with:

```
git submodule update --init
```

Install [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) before linking, as the plugins are linked into its directory. Cloning it avoids the installer's own '.zshrc', which would conflict with the one in this repo:

```
git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
```

Create these directories so that stow links only the files in this repo, not the whole directories. Otherwise apps would write their own files into the repo:

```
mkdir -p ~/.config/cider ~/.scripts ~/Pictures/Screenshots
mkdir -p ~/.local/share/themes ~/.local/share/icons ~/.local/share/color-schemes
```

Now you can link all config files using the script

```
chmod +x stow_all.sh 
./stow_all.sh 
```

Or use GNU stow to create symlinks to your home directory on a per package basis:

```
cd ~/.dotfiles/dotfiles
stow -R --target=$HOME <pkgname>
```

Once the 'zsh' package is linked, the 'stow-config' alias does the same from any directory:

```
stow-config -R <pkgname>
```

Stow stops with a conflict if a config file already exists. Move the existing file away and run it again.

### Services and shell

Enable the system services, allow your user to control NordVPN, and make zsh the login shell:

```
sudo systemctl enable --now NetworkManager bluetooth nordvpnd tailscaled
sudo usermod -aG nordvpn $USER
chsh -s /usr/bin/zsh
```

Log out and back in for the group and shell to apply. There is no display manager: logging in on tty1 starts Hyprland from '.zprofile'.

### First-time setup

```
fprintd-enroll      # Fingerprint unlock in hyprlock
nordvpn login       # VPN widget and menus
sudo tailscale up --operator=$USER  # Log in, and let the Tailscale widget connect without root
gh auth login       # New Git Project menu
```

Open 'nvim' once and let it finish installing plugins.

For Cider, start it once, quit it fully, then run '~/.scripts/cider-apply-css.sh'.

Hypridle suspends with 'suspend-then-hibernate' after 30 minutes. Hibernation needs swap space and resume configured, see the [Arch Wiki](https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation).

### Machine-specific settings

Change these for a different machine or user:

| File (in 'dotfiles/') | Setting |
| --- | --- |
| 'hypr/.config/hypr/lua/monitors.lua' | Monitor names, modes and positions, and the lid switch |
| 'hypr/.config/hypr/lua/startup.lua' | Internal display turned off when starting with the lid closed |
| 'hypr/.config/hypr/hyprpaper.conf' | Wallpaper for each monitor |
| 'hypr/.config/hypr/lua/input.lua' | Keyboard layout and mouse sensitivity |
| 'quickshell/.config/quickshell/desktopBar/widgets/Brightness.qml' | Backlight device ('intel_backlight') |
| 'quickshell/.config/quickshell/desktopBar/widgets/Battery.qml' | Battery charge limit set in the BIOS ('chargeLimit') |
| 'rofi/.config/rofi/config.rasi' | Theme path, which contains the username |
| 'gtk/.config/gtk-3.0/bookmarks' | File manager bookmarks |

### GTK theme

GTK3 apps use [Sunrise-Compact-Dark](https://github.com/i-mint/sunrise), included as a submodule in 'third_party/sunrise' and linked by the 'gtk' package. On Wayland, the theme also has to be selected with gsettings:

```
gsettings set org.gnome.desktop.interface gtk-theme Sunrise-Compact-Dark
```

OldWorld colors and the see-through background are added on top in 'dotfiles/gtk/.config/gtk-3.0/gtk.css'.

To update the theme, run the following and commit the result:

```
git submodule update --remote third_party/sunrise
```

Sunrise has no GTK4 version, so GTK4 apps use Kanagawa-Orange-Dark from the 'third_party/kanagawa' submodule, recolored with the OldWorld palette. The compiled files are stored in 'dotfiles/gtk/.config/gtk-4.0', so there is nothing to build on a new machine. To change the colors, edit 'gtk4-oldworld/palette.scss' and rebuild (requires 'sassc'):

```
./gtk4-oldworld/build.sh
```

The see-through window background is set in 'gtk4-oldworld/transparency.css'. Hyprland's own opacity is turned off for GTK and Kvantum apps automatically: 'dotfiles/hypr/.config/hypr/lua/windowrules.lua' detects them from the libraries they load. Other apps that should be fully opaque have to be added to the list in that file.

### Icons

Icons are from [Kanagawa](https://github.com/Fausto-Korpsvart/Kanagawa-GKT-Theme), included as a submodule in 'third_party/kanagawa' and linked by the 'gtk' package. Select them with:

```
gsettings set org.gnome.desktop.interface icon-theme Kanagawa
```

### Qt theme

Qt6 apps use [Kvantum](https://github.com/tsujan/Kvantum) with an OldWorld recolor of Utterly-Kanagawa, stored in 'dotfiles/qt/.config/Kvantum/OldWorld' and linked by the 'qt' package:

```
sudo pacman -S --needed kvantum qt6ct
```

KDE apps such as Dolphin also read their colors and icons from 'dotfiles/qt/.config/kdeglobals' and 'dotfiles/qt/.local/share/color-schemes/OldWorld.colors'.

## Main keybinds

All keybinds are in 'dotfiles/hypr/.config/hypr/lua/keybinds.lua'.

| Keys | Action |
| --- | --- |
| Super + Return | Terminal |
| Super + Space | App launcher |
| Super + Shift + Space | Web search |
| Super + E / F | File manager (yazi) / browser |
| Super + M | System menu |
| Super + Shift + M | Power menu |
| Super + Z | Lock |
| Super + Q | Close window |
| Super + V | Toggle floating |
| Super + H/J/K/L or arrows | Move focus |
| Super + 1-0 | Switch workspace (add Shift to move the window) |
| Super + P | Screenshot |
| Super + Shift + H | Toggle the bar |

## Updating

The updates widget runs '~/.scripts/update.sh', which updates pacman, AUR and flatpak packages. To update the dotfiles:

```
cd ~/.dotfiles
git pull --recurse-submodules
git submodule update --init
./stow_all.sh
```

## Notes

The 'waybar' package is the previous bar, kept for reference. 'lights-status.sh', 'lights-toggle.sh', 'vpn-status.sh' and 'weather.sh' were written for it and are not used by Quickshell.
The C++ templates in 'cpp' are not linked by 'stow_all.sh'.


Config styles are stored in a directory named after their respective app.
The structure of this directory mirrors that of the user's home directory.
You can manually install config files by moving the contents of each wanted app's directory to $HOME.
