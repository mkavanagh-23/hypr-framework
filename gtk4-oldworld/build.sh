#!/bin/bash
# Builds the dark and light GTK4 themes from the Kanagawa submodule with the colors in
# palette-dark.scss and palette-light.scss, and the see-through background in transparency.css

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_DIR/third_party/kanagawa/themes/src"
DEST_DIR="$REPO_DIR/dotfiles/gtk/.config/gtk-4.0"

command -v sassc >/dev/null || { echo "sassc is required: pacman -S sassc" >&2; exit 1; }
[ -d "$SRC_DIR" ] || { echo "Missing submodule, run: git submodule update --init" >&2; exit 1; }

# Build in a temporary copy, so the submodule stays unmodified
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
mkdir "$BUILD_DIR/main"
cp -r "$SRC_DIR/sass" "$BUILD_DIR/sass"
cp -r "$SRC_DIR/main/gtk-4.0" "$BUILD_DIR/main/gtk-4.0"

sed '/\$theme:/s/default/orange/' "$SRC_DIR/sass/_tweaks.scss" > "$BUILD_DIR/sass/_tweaks-temp.scss"

# build <Dark|Light> <window background>
build() {
    local mode="${1,,}"
    cp "$REPO_DIR/gtk4-oldworld/palette-$mode.scss" "$BUILD_DIR/sass/_color-palette-default.scss"
    sassc -t expanded "$BUILD_DIR/main/gtk-4.0/gtk-$1.scss" "$BUILD_DIR/gtk.css"
    sed "s/@WINDOW_BACKGROUND@/$2/" "$REPO_DIR/gtk4-oldworld/transparency.css" |
        cat "$BUILD_DIR/gtk.css" - > "$DEST_DIR/oldworld-$mode.css"
    echo "Built $DEST_DIR/oldworld-$mode.css"
}

# Same backgrounds as the quickshell bar. gtk.css picks one of the two files
build Dark "rgba(22, 22, 23, 0.5412)"
build Light "rgba(237, 235, 240, 0.65)"
