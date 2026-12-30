#!/bin/bash
# Starts Discord, and first puts BetterDiscord back if a Discord update removed it.
# Discord updates itself into a new folder each time, so a pacman hook wouldn't notice.
# Discord starts either way, just without the theme if this fails.

config="${XDG_CONFIG_HOME:-$HOME/.config}"

repair() {
    # Only repair, and leave Discord alone where BetterDiscord was never installed
    command -v bdcli >/dev/null && [[ -f $config/BetterDiscord/data/betterdiscord.asar ]] || return
    # bdcli restarts Discord if it's open, which could end a call
    pgrep -x Discord >/dev/null && return

    # The version Discord starts next, or the newest one
    local version resources
    version=$(sed -n 's/^next = "\(.*\)"$/\1/p' "$config/discord/install-state/app.toml" 2>/dev/null)
    resources="$config/discord/app-$version/resources"
    [[ -d $resources ]] || resources=$(printf '%s\n' "$config"/discord/app-*/resources | sort -V | tail -1)
    [[ -d $resources ]] || return
    grep -qs BetterDiscord "$resources/app/index.js" && return

    timeout 30 bdcli --silent install --path "$resources" ||
        notify-send "Discord" "Couldn't restore BetterDiscord, starting without the theme"

    # bdcli renames Discord's own file. Undo that if it stopped halfway, or Discord won't start
    if [[ ! -e $resources/app.asar && ! -e $resources/app/index.js && -e $resources/betterdiscord.app.asar ]]; then
        mv "$resources/betterdiscord.app.asar" "$resources/app.asar"
    fi
}

repair
exec discord "$@"
