#!/bin/bash
# Switches the desktop between the dark and light OldWorld themes.
# Usage: theme-switch.sh light|dark|toggle|status|refresh
# refresh applies the saved theme again to hyprpaper and mako, which forget it when
# they restart, or a monitor is connected

set -uo pipefail

# Not XDG_STATE_HOME, as the configs that read this folder can't all expand variables
STATE_DIR="$HOME/.local/state/oldworld"
MODE_FILE="$STATE_DIR/mode"

current_mode() {
    [[ -r $MODE_FILE && $(<"$MODE_FILE") == light ]] && echo light || echo dark
}

# Sets every wallpaper in the mode's config through hyprpaper's IPC, without restarting it.
# At login, Hyprland's startup.lua starts hyprpaper with the right config instead
apply_wallpaper() {
    local config="$HOME/.config/hypr/hyprpaper.conf" key value monitor="" path="" fit="" output
    [[ $1 == light ]] && config="$HOME/.config/hypr/hyprpaper-light.conf"
    pgrep -x hyprpaper >/dev/null || return 0

    while IFS='=' read -r key value; do
        read -r key <<<"$key"
        read -r value <<<"$value"
        case $key in
            "wallpaper {") monitor="" path="" fit=cover ;;
            monitor) monitor=$value ;;
            path) path=${value/#\~/$HOME} ;;
            fit_mode) fit=$value ;;
            "}")
                output=$(hyprctl hyprpaper wallpaper "$monitor,$path,$fit" 2>&1)
                # "Invalid monitor" only means that it isn't connected
                [[ $output == *error* && $output != *"Invalid monitor"* ]] && echo "$output" >&2
                ;;
        esac
    done <"$config"
    return 0
}

# The shared Rofi colors and config import these files if they exist
apply_rofi() {
    if [[ $1 == light ]]; then
        ln -sfn "$HOME/.local/share/rofi/themes/colors/oldworld-light.rasi" "$STATE_DIR/rofi.rasi"
        ln -sfn "$HOME/.config/rofi/light.rasi" "$STATE_DIR/rofi-config.rasi"
    else
        rm -f "$STATE_DIR/rofi.rasi" "$STATE_DIR/rofi-config.rasi"
    fi
}

# btop.conf always uses the theme called "current"
apply_btop() {
    local theme=catppuccin_mocha
    [[ $1 == light ]] && theme=oldworld-light
    ln -sfn "$theme.theme" "$HOME/.config/btop/themes/current.theme"
    # Makes a running btop load it
    pkill -USR2 -x btop
    return 0
}

# Claude Code always uses the theme called "oldworld", and reloads it when the file changes
apply_claude() {
    local themes="$HOME/.claude/themes"
    mkdir -p "$themes"
    # Renamed into place, so it never reads a half-written file
    cp "$HOME/.local/share/claude-themes/oldworld-$1.json" "$STATE_DIR/claude.json.tmp" &&
        mv "$STATE_DIR/claude.json.tmp" "$themes/oldworld.json"
}

# The password prompt and hyprpwcenter. Written in place, as they watch this file for changes
apply_hyprtoolkit() {
    cat "$HOME/.config/hypr/hyprtoolkit-$1.conf" >"$HOME/.config/hypr/hyprtoolkit.conf"
}

# Only read when qimgv starts
apply_qimgv() {
    local config="$HOME/.config/qimgv/qimgv.conf" opacity=0.54
    [[ $1 == light ]] && opacity=0.65
    mkdir -p "${config%/*}"
    cp "$HOME/.local/share/qimgv-themes/oldworld-$1.conf" "${config%/*}/theme.conf"

    # The opacity is only in its main config, next to settings it saves itself
    [[ -s $config ]] || echo "[General]" >"$config"
    sed -i -e '/^backgroundOpacity=/d' -e "/^\[General\]/a backgroundOpacity=$opacity" "$config"
}

# The Craft apps follow the desktop setting. This only selects OldWorld where no theme
# was chosen yet, as the apps write their own settings to the same file
apply_artcraft() {
    local dir="$HOME/.config/ArtCraft/themes"
    [[ -e $dir/library/oldworld.json && ! -e $dir/selection.json ]] || return 0
    cat >"$dir/selection.json" <<'EOF'
{
  "schema_version": 2,
  "revision": 1,
  "library_revision": 1,
  "suite": { "mode": "system", "theme": { "light": "oldworld", "dark": "oldworld" } },
  "shown": ["oldworld"],
  "written_by": "theme-switch.sh"
}
EOF
}

# Kvantum and qt6ct always use the same names, which are links to the theme in use
# Qt apps read all of this when they start, so open ones keep their colors
apply_qt() {
    local scheme=OldWorld accent=245,161,145 icons="Papirus-${1^}"
    local kvantum="$HOME/.config/Kvantum" kdeglobals="$HOME/.config/kdeglobals" other=""
    [[ $1 == light ]] && scheme=OldWorldLight accent=143,63,48

    mkdir -p "$kvantum/Current" "$HOME/.local/share/icons"
    ln -sfn "../$scheme/$scheme.kvconfig" "$kvantum/Current/Current.kvconfig"
    ln -sfn "../$scheme/$scheme.svg" "$kvantum/Current/Current.svg"
    ln -sfn "/usr/share/icons/$icons" "$HOME/.local/share/icons/OldWorld-Icons"

    # KDE apps such as Dolphin read their colors from here. Other settings they saved are kept
    if [[ -f $kdeglobals ]]; then
        other=$(awk '/^\[/ { skip = /^\[(General|Icons|UiSettings|Colors:.*)\]/ } !skip' "$kdeglobals")
    fi
    {
        printf '[General]\nColorScheme=%s\nAccentColor=%s\n\n' "$scheme" "$accent"
        printf '[Icons]\nTheme=%s\n\n[UiSettings]\nColorScheme=%s\n\n' "$icons" "$scheme"
        sed -n '/^\[Colors:/,$p' "$HOME/.local/share/color-schemes/$scheme.colors"
        [[ -z $other ]] || printf '\n%s\n' "$other"
    } >"$STATE_DIR/kdeglobals.tmp"
    # Through the link, as KDE's own tools would
    cat "$STATE_DIR/kdeglobals.tmp" >"$kdeglobals" && rm "$STATE_DIR/kdeglobals.tmp"
}

# Ghostty and other apps that follow the system's light or dark setting
apply_system() {
    gsettings set org.gnome.desktop.interface color-scheme "prefer-$1"
    # GTK3 apps only follow the theme name
    gsettings set org.gnome.desktop.interface gtk-theme "Sunrise-Compact-${1^}"
    gsettings set org.gnome.desktop.interface icon-theme "Papirus-${1^}"
    # The same in both modes. Other apps get it from fontconfig
    gsettings set org.gnome.desktop.interface monospace-font-name "GeistMono Nerd Font Mono 11"
}

apply_mako() {
    pgrep -x mako >/dev/null || return 0
    if [[ $1 == light ]]; then
        makoctl mode -a light >/dev/null
    else
        makoctl mode -r light >/dev/null
    fi
}

apply_hyprland() {
    local output
    [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || return 0
    output=$(hyprctl eval 'package.loaded["lua.mode"] = nil; package.loaded["lua.theme"] = nil; require("lua.theme")' 2>&1)
    [[ $output == ok ]] || echo "Hyprland: $output" >&2
}

case ${1:-} in
    light | dark) mode=$1 ;;
    toggle) [[ $(current_mode) == light ]] && mode=dark || mode=light ;;
    status) current_mode; exit ;;
    refresh)
        mode=$(current_mode)
        apply_wallpaper "$mode"
        apply_mako "$mode"
        exit
        ;;
    *) echo "Usage: ${0##*/} light|dark|toggle|status|refresh" >&2; exit 2 ;;
esac

mkdir -p "$STATE_DIR"
# Renamed into place, so programs watching the file never read it half-written
printf '%s\n' "$mode" >"$MODE_FILE.tmp" && mv "$MODE_FILE.tmp" "$MODE_FILE" || exit 1

apply_wallpaper "$mode"
apply_rofi "$mode"
apply_hyprland
apply_mako "$mode"
apply_btop "$mode"
apply_claude "$mode"
apply_hyprtoolkit "$mode"
apply_qimgv "$mode"
apply_artcraft
apply_qt "$mode"
apply_system "$mode"
