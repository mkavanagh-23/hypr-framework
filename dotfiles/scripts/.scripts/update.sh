#!/usr/bin/env bash
# Updates the system interactively. Opened in a terminal by the updates widget.

# Have the bar check again, also when cancelled or when the terminal is closed
trap 'qs -c desktopBar ipc call updates refresh >/dev/null 2>&1' EXIT

heading() {
  printf '\n\e[1;34m:: %s\e[0m\n\n' "$1"
}

failed=()

heading "Updating pacman and AUR packages"
paru -Syu --review --sudoloop || failed+=("paru")

heading "Updating flatpaks"
flatpak update || failed+=("flatpak")

if ((${#failed[@]})); then
  printf '\n\e[1;31mNot completed: %s\e[0m\n' "${failed[*]}"
else
  printf '\n\e[1;32mDone\e[0m\n'
fi

read -rsn1 -p "Press any key to close"
