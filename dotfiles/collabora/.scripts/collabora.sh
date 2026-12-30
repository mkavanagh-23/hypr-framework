#!/bin/bash
# Starts Collabora Office with the OldWorld colors.
# It only reads styles from its folder in /usr, which belongs to root and is replaced by updates.
# So it gets to see a copy of two files with the colors added, and nothing in /usr changes.
# It starts either way, just without the theme if this fails.

styles=/usr/share/coolwsd/browser/dist
theme="$HOME/.local/share/collabora-theme/oldworld.css"
copies="${XDG_RUNTIME_DIR:-/tmp}/collabora-theme"

# The window itself, and the strip with the tabs
files=(branding.css color-palette.css)

themed=(bwrap --dev-bind / /)
prepare() {
    command -v bwrap >/dev/null && [[ -r $theme ]] && mkdir -p -m 700 "$copies" || return
    local file
    for file in "${files[@]}"; do
        # Made again each time, so they match the installed version
        cat "$styles/$file" "$theme" >"$copies/$file" || return
        themed+=(--ro-bind "$copies/$file" "$styles/$file")
    done
    "${themed[@]}" true
}

prepare 2>/dev/null && exec "${themed[@]}" coda-qt "$@"
exec coda-qt "$@"
