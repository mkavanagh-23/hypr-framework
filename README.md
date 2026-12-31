# Hyprland .dotfiles

Themed with colors based on [OldWorld](https://github.com/dgox16/oldworld.nvim).

Powered by: [Hyprland](https://github.com/hyprwm/Hyprland), [Quickshell](https://quickshell.org/), [Hyprlock](https://github.com/hyprwm/hyprlock), [rofi](https://github.com/davatorium/rofi), [mako](https://github.com/emersion/mako), and [Ghostty](https://ghostty.org/).

![Framework Laptop 13 Pro running Neovim on the Hyprland desktop](render.png)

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
  networkmanager tailscale bluez blueman upower fprintd sway-contrib wl-clipboard cliphist libnotify \
  xdg-utils psmisc jq pacman-contrib flatpak kvantum qt6ct papirus-icon-theme \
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
paru -S carapace-bin zen-browser-bin nordvpn-bin papirus-folders
```

'.zshrc' loads carapace in every shell. NordVPN is used by the VPN widget and menus.

### Optional

| Package | Used for |
| --- | --- |
| thunar, discord | Apps opened by keybinds |
| gvfs | Trash and removable drives in Thunar |
| tmux, tmux-sessionizer (AUR) | Project picker opened by Super + T, and opening the new project at the end of 'gh-new-repo.sh' |
| betterdiscord-installer-bin, bdcli-bin (AUR) | Theming Discord, see [Discord](#discord) |
| betterbird-bin (AUR) | Mail client opened by Super + N, themed with 'betterbird/setup.sh' |
| screen | Serial Monitor in the system menu (Super + M), for devices such as an Arduino. Needs the 'uucp' group, see [Services and shell](#services-and-shell) |
| yt-dlp | 'video-download.sh' |
| chafa | Viewing images in the terminal |
| [Cider](https://cider.sh/) | Music player, themed with 'cider-apply-css.sh' |
| [Claude Code](https://claude.com/claude-code) | Neovim's claudecode plugin |
| mpv | Video player |
| qimgv (AUR) | Image viewer |
| [ArtCraft Launcher](https://github.com/storytold/craft-launcher), PhotoCraft | Image editing. Download the packages from its releases page |
| localsend (AUR) | Sending files to other devices |
| collabora-office-bin (AUR), bubblewrap | Office apps. bubblewrap is needed for the theme |
| vim | Default editor in SSH sessions, see '.zshrc' |
| powershell-bin (AUR) | PowerShell, started with 'pwsh' |
| hyprpwcenter | Audio settings window |
| sassc | Rebuilding the GTK4 theme |

## Installation

First, check out the dotfiles repo in your $HOME directory using git:

```
git clone --recurse-submodules git@github.com:mkavanagh-23/hypr-framework.git ~/.dotfiles
cd ~/.dotfiles
```

This needs an SSH key added to GitHub. Without one, clone 'https://github.com/mkavanagh-23/hypr-framework.git' instead.

The zsh plugins and GTK themes are git submodules. If you cloned without `--recurse-submodules`, fetch them with:

```
git submodule update --init
```

Install [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) before linking, as the plugins are linked into its directory. Cloning it avoids the installer's own '.zshrc', which would conflict with the one in this repo:

```
git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
```

Create these directories so that stow links only the files in this repo, not the whole directories. Otherwise apps would write their own files into the repo:

```
mkdir -p ~/.config/cider ~/.config/BetterDiscord/themes ~/.config/ArtCraft/themes/library ~/.scripts ~/Pictures/Screenshots
mkdir -p ~/.local/share/themes ~/.local/share/icons ~/.local/share/color-schemes ~/.local/share/applications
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

### First theme

Some links and files depend on the theme in use, so they aren't in the repo. Create them by selecting a theme, and let bat load its themes:

```
~/.scripts/theme-switch.sh dark
bat cache --build
```

### Services and shell

Enable the system services, allow your user to control NordVPN, and make zsh the login shell:

```
sudo systemctl enable --now NetworkManager bluetooth nordvpnd tailscaled
sudo usermod -aG nordvpn $USER
chsh -s /usr/bin/zsh
```

To use serial devices, also add your user to the group that owns them:

```
sudo usermod -aG uucp $USER
```

Log out and back in for the groups and shell to apply. There is no display manager: logging in on tty1 starts Hyprland from '.zprofile'.

### First-time setup

```
fprintd-enroll      # Fingerprint unlock in hyprlock
nordvpn login       # VPN widget and menus
sudo tailscale up --operator=$USER  # Log in, and let the Tailscale widget connect without root
gh auth login       # New Git Project menu
```

Open 'nvim' once and let it finish installing plugins.

For Cider, start it once, quit it fully, then run '~/.scripts/cider-apply-css.sh'. It covers both light and dark mode, and Cider switches between them while it runs.

Hypridle suspends with 'suspend-then-hibernate' after 30 minutes. Hibernation needs swap space and resume configured, see the [Arch Wiki](https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation).

### Dark and light mode

Right-click the time in the bar to switch between dark and light mode, or use the system menu (Super + M). Both run '~/.scripts/theme-switch.sh', which can also be used directly:

```
~/.scripts/theme-switch.sh light|dark|toggle|status
```

The choice is saved in '~/.local/state/oldworld/mode' and kept after a restart. Switching never changes files tracked by git.

Most apps switch while they are open. These need something more:

- Dolphin, qimgv and other Qt apps have to be opened again
- Collabora Office has to be closed and opened again. It's only themed when started from Rofi, by opening a file, or with '~/.scripts/collabora.sh', not with 'coda-qt'
- An open terminal's prompt, fzf and syntax highlighting change at the next prompt
- Zen, Betterbird, Cider and Discord have to be set up once, see below
- Claude Code needs its theme selected once: run '/theme' in it and choose OldWorld
- LocalSend needs its color set once: under Settings, set the theme to System and the color to custom, with 'F5A191'
- ArtCraft Launcher (0.21.3 or later) needs its theme selected once, in its appearance settings. PhotoCraft gets it from 'theme-switch.sh'

The light colors are derived from OldWorld, which only has dark variants. Hyprland's and hyprlock's light colors are in 'dotfiles/hypr/.config/hypr', and those of other apps are in files called 'oldworld-light' or 'OldWorldLight' in their own package.

### Discord

The theme needs [BetterDiscord](https://betterdiscord.app). Client mods are against Discord's terms of service, so using it is at your own risk. Install it with its installer, then in Discord's settings:

1. Under Appearance, set the theme to follow the computer
2. Under BetterDiscord > Themes, turn on OldWorld
3. Under BetterDiscord > Settings, turn on Transparency for the see-through background, and restart Discord

A Discord update can remove BetterDiscord. Super + D and the Discord entry in Rofi run '~/.scripts/discord.sh', which puts it back before starting Discord. This needs bdcli-bin. If the theme is gone after Discord updated itself, quit Discord fully and open it again.

### Bedroom lights

The lights widget in the bar controls two lamps through Home Assistant, using '~/.scripts/lights.sh'. The names of the lamps are at the top of that script. The token and addresses are private, so they go in '~/.secrets/homeassistant-local', outside this repo:

```
HA_API_KEY='...'                    # Long-lived access token, from your Home Assistant profile
HA_IP='address:8123'                # On the home network
HA_TAILSCALE_IP='address:8123'      # The Tailscale IP address, not a name
```

Make it readable only by you with 'chmod 600 ~/.secrets/homeassistant-local'. Then run this once at home, over Wi-Fi or ethernet and without a VPN:

```
~/.scripts/lights.sh trust-network
```

It remembers the router, as the token is sent unencrypted and other networks can have a different device at the same address. The home address is only used behind that router, and the Tailscale address only while Tailscale is connected. When neither works, the widget is hidden.

### Machine-specific settings

Change these for a different machine or user:

| File (in 'dotfiles/') | Setting |
| --- | --- |
| 'hypr/.config/hypr/lua/monitors.lua' | Monitor names, modes and positions, and the lid switch |
| 'hypr/.config/hypr/lua/startup.lua' | Internal display turned off when starting with the lid closed |
| 'hypr/.config/hypr/hyprpaper.conf', 'hyprpaper-light.conf' | Wallpaper for each monitor, in dark and light mode |
| 'hypr/.config/hypr/lua/input.lua' | Keyboard layout and mouse sensitivity |
| 'quickshell/.config/quickshell/desktopBar/widgets/Battery.qml' | Battery charge limit set in the BIOS ('chargeLimit') |

### Boot theme

The setup of GRUB, Plymouth and the console colors is backed up in 'system', which isn't linked by stow. See [system/README.md](system/README.md) for checking and restoring it.

### GTK theme

GTK3 apps use [Sunrise-Compact-Dark](https://github.com/i-mint/sunrise), included as a submodule in 'third_party/sunrise'. The 'gtk' package has two themes based on it, 'Sunrise-Compact-Dark' and 'Sunrise-Compact-Light', which set the OldWorld colors. 'theme-switch.sh' selects one of them with gsettings.

The rules that use these colors, and the see-through background, are in 'dotfiles/gtk/.config/gtk-3.0/gtk.css'.

To update the theme, run the following and commit the result:

```
git submodule update --remote third_party/sunrise
```

Sunrise has no GTK4 version, so GTK4 apps use Kanagawa-Orange-Dark from the 'third_party/kanagawa' submodule, recolored with the OldWorld palette. The compiled files are stored in 'dotfiles/gtk/.config/gtk-4.0', so there is nothing to build on a new machine. To change the colors, edit 'palette-dark.scss' or 'palette-light.scss' in 'gtk4-oldworld' and rebuild (requires 'sassc'):

```
./gtk4-oldworld/build.sh
```

The see-through window background is set in 'gtk4-oldworld/transparency.css'. Hyprland keeps all windows opaque, so only apps whose own theme draws a see-through background show the wallpaper.

### Icons

Icons are from [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme): 'Papirus-Dark' in dark mode and 'Papirus-Light' in light mode. '~/.scripts/theme-switch.sh' selects them together with the rest of the theme. To select them by hand:

```
gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark
```

The folders are recolored with 'papirus-folders' from the AUR, in the same color for both modes because they share some of the icons:

```
for t in Papirus Papirus-Dark Papirus-Light; do sudo papirus-folders -C paleorange -t $t; done
```

### Qt theme

Qt6 apps use [Kvantum](https://github.com/tsujan/Kvantum) with an OldWorld recolor of Utterly-Kanagawa, stored in 'dotfiles/qt/.config/Kvantum/OldWorld' (dark) and 'OldWorldLight', and linked by the 'qt' package:

```
sudo pacman -S --needed kvantum qt6ct
```

KDE apps such as Dolphin also read their colors and icons from '~/.config/kdeglobals'. 'theme-switch.sh' writes it from the color schemes in 'dotfiles/qt/.local/share/color-schemes', and keeps other settings that KDE apps save there.

### Zen Browser

The dark and light themes are in 'zen/', and Zen switches between them while it runs. Open Zen once to create a profile, close it, then link the theme into the profile:

```
~/.dotfiles/zen/setup.sh
```

Zen's own theme has to be 'System theme — auto' in 'about:addons', which is the default. Mods, the extensions themselves and the workspace colors are not included.

The Bitwarden, Dark Reader, SponsorBlock, Tampermonkey, uBlock Origin and Zen Internet extensions are themed too, if they're installed. Set Bitwarden's theme to System in its settings, under Appearance, and keep Tampermonkey's layout on Default.

### Unraid

The theme for Unraid's web interface is 'unraid/oldworld.css'. It needs Unraid 7.2 or later and the [ThemeUI](https://github.com/onyxhq-dev/ThemeUI) plugin, and follows the light or dark setting of the device that opens the page. Under Settings > ThemeUI:

1. Turn on ThemeUI, and set the theme to Black and White
2. Paste this into Custom CSS Override, and apply:

```
@import url("https://cdn.jsdelivr.net/gh/mkavanagh-23/hypr-framework@main/unraid/oldworld.css");
```

The page is see-through in Zen once 'zen/setup.sh' has linked 'zen/userContent.css', and solid in other browsers.

GitHub's own raw links don't work here, as browsers refuse to load them as CSS. The login page keeps the Black and White theme, because ThemeUI doesn't load custom CSS there.

### qBittorrent

The theme for qBittorrent's web interface is 'qbittorrent/oldworld.css'. It's written for version 5.2.2, and follows the light or dark setting of the device that opens the page, as long as the color scheme under Options > Behavior is Auto.

qBittorrent can only load a theme as part of a full copy of its web interface. This downloads the official one and adds the theme, as the folder 'qbittorrent/webui':

```
~/.dotfiles/qbittorrent/build.sh 5.2.2
```

1. Copy the 'webui' folder to the machine that runs qBittorrent. With Docker, put it in the folder that is mounted as '/config'
2. Under Options > WebUI, turn on 'Use alternative WebUI', and set the files location to the folder as qBittorrent sees it, such as '/config/webui'
3. Save, and reload the page without the cache (Ctrl + Shift + R)

The version has to match the one that qBittorrent runs, so build and copy the folder again after an update. The interface is in English only.

The page is see-through in Zen once 'zen/setup.sh' has linked 'zen/userContent.css', and solid in other browsers.

### Jellyfin

The theme for Jellyfin's web interface is 'jellyfin/oldworld.css'. It's written for version 12.4, and follows the light or dark setting of the device that opens the page. Under Dashboard > Branding, paste this into Custom CSS code, and save:

```
@import url("https://cdn.jsdelivr.net/gh/mkavanagh-23/hypr-framework@main/jellyfin/oldworld.css");
```

This is stored on the server, so it applies to the login page and to everyone who uses the server. The box under Settings > Display takes the same line, but only for the browser it's set in, and not on the login page. Keep the theme under Settings > Display on Dark.

The dashboard doesn't load custom CSS, only themes from the server's files. To theme it too, 'jellyfin/dashboard/theme.css' takes the place of the built-in WMC theme:

1. Copy the file to the machine that runs Jellyfin
2. Mount it over 'themes/wmc/theme.css' in the folder of the web interface. That's '/jellyfin/jellyfin-web' in the official Docker image, and '/usr/share/jellyfin/web' in the one from LinuxServer.io
3. Restart Jellyfin, and set Settings > Display > Server Dashboard theme to WMC

The page is see-through in Zen once 'zen/setup.sh' has linked 'zen/userContent.css', and solid in other browsers.

### Betterbird

The dark and light themes are in 'betterbird/', and Betterbird switches between them while it runs. Open Betterbird once to create a profile, close it, then link the theme into the profile:

```
~/.dotfiles/betterbird/setup.sh
```

As in Zen, the theme in Betterbird's own settings has to be 'System theme — auto', which is the default.

## Main keybinds

All keybinds are in 'dotfiles/hypr/.config/hypr/lua/keybinds.lua'.

| Keys | Action |
| --- | --- |
| Super + Return | Terminal |
| Super + Space | App launcher |
| Super + Shift + Space | Web search |
| Super + E / F | File manager (yazi) / browser |
| Super + C | Clipboard history |
| Super + T | Open a project in tmux (tms) |
| Super + M | System menu |
| Super + Shift + M | Power menu |
| Super + Z | Lock |
| Super + Q | Close window |
| Super + V | Toggle floating |
| Super + H/J/K/L or arrows | Move focus |
| Super + 1-0 | Switch workspace (add Shift to move the window) |
| Super + P | Screenshot |
| Super + Shift + H | Toggle the bar |

The clipboard history is only kept in memory, so it's empty after a restart. Passwords are left out if the password manager marks them. For one that can't, such as Bitwarden's browser extension, set it to clear the clipboard after a short time. The password then also leaves the history.

## Updating

The updates widget runs '~/.scripts/update.sh', which updates pacman, AUR and flatpak packages. To update the dotfiles:

```
cd ~/.dotfiles
git pull --recurse-submodules
git submodule update --init
./stow_all.sh
~/.scripts/theme-switch.sh "$(~/.scripts/theme-switch.sh status)"
```

The last command selects the current theme again, in case an update added files that depend on it.

## Notes

The C++ templates in 'cpp' are not linked by 'stow_all.sh'.


Config styles are stored in a directory named after their respective app.
The structure of this directory mirrors that of the user's home directory.
You can manually install config files by moving the contents of each wanted app's directory to $HOME.
