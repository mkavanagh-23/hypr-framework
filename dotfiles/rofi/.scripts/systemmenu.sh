#!/bin/bash

# Get the current VPN status
if nordvpn status | grep -q "Status: Connected"; then
  vpn_option="Disconnect VPN"
else
  vpn_option="Connect VPN"
fi

# Name the theme that would be switched to
if [[ $("$HOME/.scripts/theme-switch.sh" status) == light ]]; then
  theme_option="Dark Mode"
else
  theme_option="Light Mode"
fi


# Define menu options and corresponding actions
options=(
  "Power"
  "Network Settings"
  "$vpn_option"
  "$theme_option"
  "New Git Project"
  "Serial Monitor"
  "Print Screen"
)

# Create associative array mapping text to actions
declare -A actions
actions["Power"]="$HOME/.scripts/powermenu.sh"
actions["Network Settings"]="ghostty -e zsh -c 'sleep 0.2 && nmtui'"
actions["$vpn_option"]="$HOME/.scripts/vpn-connect.sh"
actions["$theme_option"]="$HOME/.scripts/theme-switch.sh toggle"
actions["New Git Project"]="$HOME/.scripts/gh-new-repo.sh"
actions["Serial Monitor"]="$HOME/.scripts/serialmonitor.sh"
actions["Print Screen"]="grimshot --notify savecopy screen"

# Prompt user using rofi in dmenu mode
choice=$(printf '%s\n' "${options[@]}" | rofi -dmenu -p "System Menu" -i -theme oldworld-purple)

# Run the corresponding command if valid choice was made
if [[ -n "$choice" && -n "${actions[$choice]}" ]]; then
  eval "${actions[$choice]}"
fi

