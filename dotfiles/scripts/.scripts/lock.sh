#!/bin/bash
# Locks the screen with the lock screen for the current theme

pidof hyprlock >/dev/null && exit

light="$HOME/.config/hypr/hyprlock-light.conf"
if [[ $("$HOME/.scripts/theme-switch.sh" status) == light && -f $light ]]; then
    hyprlock -c "$light" && exit
fi
# Dark, or the light one failed. The screen must lock either way
exec hyprlock
