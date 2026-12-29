# Hyprland .dotfiles

Themed with colors based on [OldWorld](https://github.com/dgox16/oldworld.nvim).

Powered by: [Hyprland](https://github.com/hyprwm/Hyprland), [waybar](https://github.com/Alexays/Waybar), [Hyprlock](https://github.com/hyprwm/hyprlock), [wlogout](https://github.com/ArtsyMacaw/wlogout), and [wofi](https://hg.sr.ht/~scoopta/wofi).
<div align="center">
    <img src="https://github.com/mkavanagh-23/dotfiles/blob/e3ce95ec50e0e9bf6d60c2fecade10522f35c2ae/screenshots/fetch_menu.png" width="640" height="360"/>
    <img src="https://github.com/mkavanagh-23/dotfiles/blob/e3ce95ec50e0e9bf6d60c2fecade10522f35c2ae/screenshots/nvim_split.png" width="640" height="360"/>
</div>

This directory contains the dotfiles for my system. 
Designed for use on Arch Linux with scripts and packages for a T2 macBook. See the full [T2 Linux project](https://wiki.t2linux.org/).


## Dependencies

Ensure you have the following installed on your system:

### Git

```
pacman -S git
```

### Stow

These files use [GNU Stow](https://www.gnu.org/software/stow/) to manage dotfiles in the user's home directory. Dotfiles are stored in '~/.dotfiles/dotfiles' with each package's files stored in a respective directory. Dotfiles are then symlinked into the user's home directory with the 'stow --target=$HOME' command.

```
pacman -S stow
```

## Installation

First, check out the dotfiles repo in your $HOME directory using git:

```
git clone --recurse-submodules git@github.com:mkavanagh-23/hypr-framework.git ~/.dotfiles
cd ~/.dotfiles
```

The zsh plugins, GTK theme and icons are git submodules. If you cloned without `--recurse-submodules`, fetch them with:

```
git submodule update --init
```

Create the user themes and icons directories so that stow links only the themes in this repo, not the whole directories:

```
mkdir -p ~/.local/share/themes ~/.local/share/icons ~/.local/share/color-schemes
```

Now you can link all config files using the script

```
chmod +x stow_all.sh 
./stow_all.sh 
```

Or use GNU stow to create symlinks to your home directory on a per package basis:

```
stow -R --target=$HOME <pkgname>
```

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
pacman -S kvantum qt6ct
```

KDE apps such as Dolphin also read their colors and icons from 'dotfiles/qt/.config/kdeglobals' and 'dotfiles/qt/.local/share/color-schemes/OldWorld.colors'.

## Notes

Config styles are stored in a directory named after their respective app.
The structure of this directory mirrors that of the user's home directory.
You can manually install config files by moving the contents of each wanted app's directory to $HOME.
